import 'dart:typed_data';

import 'package:apple_music_stream/apple_music_stream.dart'
    show
        AppleFragmentSlot,
        AppleTrackIndex,
        Mp4Box,
        boxBytes,
        buildAppleTrackHeader,
        findMp4Box,
        makeMp4Box,
        mp4Children,
        parseAppleInitSegment,
        readMp4Box,
        readU32,
        writeU32;
import 'package:flutter_test/flutter_test.dart';

Uint8List _u16(int value) => Uint8List.fromList(<int>[(value >> 8) & 0xff, value & 0xff]);

Uint8List _u32(int value) => Uint8List.fromList(<int>[
      (value >> 24) & 0xff,
      (value >> 16) & 0xff,
      (value >> 8) & 0xff,
      value & 0xff,
    ]);

Uint8List _fullBox(String type, int version, int flags, List<int> payload) => makeMp4Box(
      type,
      <Uint8List>[
        Uint8List.fromList(<int>[
          version,
          (flags >> 16) & 0xff,
          (flags >> 8) & 0xff,
          flags & 0xff,
          ...payload,
        ]),
      ],
    );

Uint8List _sampleEntryHeader({
  required int channels,
  required int sampleRate,
  int dataReferenceIndex = 1,
}) {
  final header = Uint8List(28);
  header[7] = dataReferenceIndex & 0xff;
  header.setAll(16, _u16(channels));
  header.setAll(18, _u16(16));
  header.setAll(24, _u32(sampleRate << 16));
  return header;
}

Uint8List _sinf({String originalFormat = 'mp4a'}) => makeMp4Box('sinf', <Uint8List>[
      makeMp4Box('frma', <Uint8List>[Uint8List.fromList(originalFormat.codeUnits)]),
      _fullBox('schm', 0, 0, <int>[0, 0, 0, 1, ...'cenc'.codeUnits]),
      makeMp4Box('schi', <Uint8List>[
        _fullBox('tenc', 0, 0, <int>[0, 0, 1, 8]),
      ]),
    ]);

Uint8List _esds({required int sampleRateIndex, required int channels}) {
  final asc = (2 << 11) | (sampleRateIndex << 7) | (channels << 3);
  return makeMp4Box('esds', <Uint8List>[
    Uint8List.fromList(<int>[
      0, 0, 0, 0, //
      0x03, 0x80, 0x80, 0x80, 0x1c, 0, 1, 0, //
      0x04, 0x80, 0x80, 0x80, 0x14, 0x40, 0x15, //
      0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, //
      0x05, 0x80, 0x80, 0x80, 0x02, (asc >> 8) & 0xff, asc & 0xff,
      0x06, 0x80, 0x80, 0x80, 0x01, 0x02,
    ]),
  ]);
}

/// Builds a playable-shaped init segment whose encrypted sample entry either
/// carries an esds or leaves the decoder config inside sinf only.
Uint8List _initSegment({
  required String entryType,
  required int sampleRate,
  required int channels,
  bool withEsds = false,
}) {
  final entryChildren = <Uint8List>[
    _sampleEntryHeader(channels: channels, sampleRate: sampleRate),
    _sinf(),
    if (withEsds) _esds(sampleRateIndex: 4, channels: channels),
  ];
  final entry = makeMp4Box(entryType, entryChildren);
  return _wrapInit(entry);
}

/// Wraps a single sample entry into a playable-shaped init segment.
Uint8List _wrapInit(Uint8List entry) {
  final stsd = _fullBox('stsd', 0, 0, <int>[0, 0, 0, 1]);
  final stsdBox = makeMp4Box('stsd', <Uint8List>[
    Uint8List.sublistView(stsd, 8),
    entry,
  ]);
  final stbl = makeMp4Box('stbl', <Uint8List>[stsdBox]);
  final minf = makeMp4Box('minf', <Uint8List>[
    _fullBox('smhd', 0, 0, <int>[0, 0, 0, 0]),
    stbl,
  ]);
  final mdia = makeMp4Box('mdia', <Uint8List>[
    _fullBox('mdhd', 0, 0, <int>[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xbb, 0x80, 0, 0, 0, 0]),
    minf,
  ]);
  final trak = makeMp4Box('trak', <Uint8List>[
    _fullBox('tkhd', 0, 3, <int>[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
    mdia,
  ]);
  final moov = makeMp4Box('moov', <Uint8List>[
    _fullBox('mvhd', 0, 0, <int>[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xbb, 0x80, 0, 0, 0, 0]),
    trak,
  ]);
  final ftyp = makeMp4Box('ftyp', <Uint8List>[
    Uint8List.fromList(<int>[...'M4A '.codeUnits, 0, 0, 0, 0, ...'M4A '.codeUnits]),
  ]);
  return Uint8List.fromList(<int>[...ftyp, ...moov]);
}

Mp4Box _firstEntry(Uint8List moov) {
  final root = readMp4Box(moov, 0);
  final stsd = findMp4Box(moov, root, 'stsd', true);
  expect(stsd, isNotNull);
  final entries = mp4Children(moov, stsd!, stsd.body + 8);
  expect(entries, isNotEmpty);
  return entries.first;
}

/// Sample entries carry a 28 byte header before their child boxes.
Mp4Box _entryChildren(Mp4Box entry) =>
    Mp4Box(entry.type, entry.start, entry.end, entry.body + 28, entry.headerSize + 28);

int _sampleRateIndex(int sampleRate) => const <int>[
      96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350,
    ].indexOf(sampleRate);

void main() {
  test('encrypted entry without esds gains a synthesized AAC esds', () {
    final init = parseAppleInitSegment(_initSegment(
      entryType: 'enca',
      sampleRate: 44100,
      channels: 2,
    ));
    final entry = _firstEntry(init.moov);
    expect(entry.type, 'mp4a');
    final esds = findMp4Box(init.moov, _entryChildren(entry), 'esds');
    expect(esds, isNotNull, reason: 'missing esds makes BASS report code 41');

    final body = esds!.body;
    final config = init.moov.sublist(body + 35, body + 37);
    final asc = (config[0] << 8) | config[1];
    final expected = (2 << 11) | (_sampleRateIndex(44100) << 7) | (2 << 3);
    expect(asc, expected);
    expect(readU32(init.moov, esds.start), esds.end - esds.start);
  });

  test('synthesized esds follows the sample entry sample rate and channels', () {
    final init = parseAppleInitSegment(_initSegment(
      entryType: 'enca',
      sampleRate: 48000,
      channels: 1,
    ));
    final entry = _firstEntry(init.moov);
    final esds = findMp4Box(init.moov, _entryChildren(entry), 'esds')!;
    final config = init.moov.sublist(esds.body + 35, esds.body + 37);
    final asc = (config[0] << 8) | config[1];
    expect(asc, (2 << 11) | (_sampleRateIndex(48000) << 7) | (1 << 3));
  });

  test('existing esds is rebuilt instead of duplicated', () {
    final init = parseAppleInitSegment(_initSegment(
      entryType: 'enca',
      sampleRate: 44100,
      channels: 2,
      withEsds: true,
    ));
    final entry = _firstEntry(init.moov);
    final esds = findMp4Box(init.moov, _entryChildren(entry), 'esds')!;
    final children = mp4Children(init.moov, entry, entry.body + 28);
    expect(children.where((child) => child.type == 'esds').length, 1);
    final config = init.moov.sublist(esds.body + 35, esds.body + 37);
    expect((config[0] << 8) | config[1], 0x1210);
  });

  test('malformed Apple esds is replaced by a clean one', () {
    // 真实 Apple init 的 esds：DecoderSpecificInfo 声明 8 字节，实际只写 2 字节 ASC
    // 就把 SLConfig 接了进去，后面还重复一份 SL 描述符。原样透传会让 BASS 报 code 41。
    final malformed = makeMp4Box('esds', <Uint8List>[
      Uint8List.fromList(<int>[
        0, 0, 0, 0, //
        0x03, 0x80, 0x80, 0x80, 0x28, 0, 1, 0, //
        0x04, 0x80, 0x80, 0x80, 0x1a, 0x40, 0x15, //
        0, 0, 0, 0, 0, 0x04, 0x7c, 0x70, 0, 0x03, 0xe6, 0xf9, //
        0x05, 0x80, 0x80, 0x80, 0x08, 0x12, 0x10, //
        0x06, 0x80, 0x80, 0x80, 0x01, 0x02, //
        0x06, 0x80, 0x80, 0x80, 0x01, 0x02,
      ]),
    ]);
    final entry = makeMp4Box('enca', <Uint8List>[
      _sampleEntryHeader(channels: 2, sampleRate: 44100),
      _sinf(),
      malformed,
    ]);
    final init = parseAppleInitSegment(_wrapInit(entry));
    final parsed = _firstEntry(init.moov);
    final esds = findMp4Box(init.moov, _entryChildren(parsed), 'esds')!;
    expect(esds.end - esds.start, 51);
    final config = init.moov.sublist(esds.body + 35, esds.body + 37);
    expect((config[0] << 8) | config[1], 0x1210);
  });

  test('plain mp4a entry without esds also gains one', () {
    final init = parseAppleInitSegment(_initSegment(
      entryType: 'mp4a',
      sampleRate: 44100,
      channels: 2,
    ));
    final entry = _firstEntry(init.moov);
    expect(entry.type, 'mp4a');
    expect(findMp4Box(init.moov, _entryChildren(entry), 'esds'), isNotNull);
  });

  test('encrypted entry keeps its 28 byte header and drops sinf', () {
    final init = parseAppleInitSegment(_initSegment(
      entryType: 'enca',
      sampleRate: 44100,
      channels: 2,
    ));
    final entry = _firstEntry(init.moov);
    expect(findMp4Box(init.moov, _entryChildren(entry), 'sinf'), isNull);
    final header = boxBytes(init.moov, Mp4Box('raw', entry.body, entry.body + 28, entry.body, 0));
    expect(header.length, 28);
    expect(readU32(init.moov, entry.start), entry.end - entry.start);
    expect(readU32(init.moov, entry.body + 24) >> 16, 44100);
  });

  test('writeU32 writes big endian into a fresh buffer', () {
    final buffer = Uint8List(4);
    writeU32(buffer, 0, 0x01020304);
    expect(buffer, <int>[1, 2, 3, 4]);
    expect(readU32(buffer, 0), 0x01020304);
  });

  test('track header holds header bytes only so media falls through to fragments', () {
    final init = parseAppleInitSegment(_initSegment(
      entryType: 'mp4a',
      sampleRate: 44100,
      channels: 2,
    ));
    const index = AppleTrackIndex(
      sampleSizes: <int>[100, 200],
      sampleDurations: <int>[1024, 1024],
      fragments: <AppleFragmentSlot>[
        AppleFragmentSlot(0, 300, 0, 300),
      ],
      sampleBytes: 300,
    );
    final header = buildAppleTrackHeader(init, index);
    // Regression: the header buffer used to be allocated at totalSize and
    // zero-filled past ftyp+moov+mdat, so read() served the whole file from
    // it and _loadFragment was unreachable (silent playback, instant end).
    expect(header.bytes.length, lessThan(header.totalSize));
    expect(header.totalSize, header.bytes.length + 300);
    expect(String.fromCharCodes(header.bytes.sublist(4, 8)), 'ftyp');
    expect(
      String.fromCharCodes(header.bytes.sublist(header.bytes.length - 4)),
      'mdat',
    );
    expect(header.fragments.single.virtualStart, header.bytes.length);
  });
}

