import 'dart:typed_data';

import 'windows_temari.dart';

/// Minimal ISO-BMFF reader used by the Windows Apple Music stream.
final class Mp4Box {
  const Mp4Box(this.type, this.start, this.end, this.body, this.headerSize);

  final String type;
  final int start;
  final int end;
  final int body;
  final int headerSize;
}

Mp4Box readMp4Box(Uint8List data, int start, [int? limit]) {
  final end = limit ?? data.length;
  if (start < 0 || start + 8 > end) {
    throw const WindowsAppleStreamException('MP4 盒头不完整');
  }
  var size = readU32(data, start);
  var headerSize = 8;
  if (size == 1) {
    if (start + 16 > end) {
      throw const WindowsAppleStreamException('MP4 扩展盒头不完整');
    }
    size = readU64(data, start + 8);
    headerSize = 16;
  } else if (size == 0) {
    size = end - start;
  }
  if (size < headerSize || start + size > end) {
    throw WindowsAppleStreamException('MP4 盒 ${readAscii(data, start + 4, 4)} 长度无效');
  }
  final boxEnd = start + size;
  final type = readAscii(data, start + 4, 4);
  var body = start + headerSize;
  if (type == 'uuid' && body + 16 <= boxEnd) body += 16;
  return Mp4Box(type, start, boxEnd, body, headerSize);
}

List<Mp4Box> mp4Children(Uint8List data, Mp4Box parent, [int? from]) {
  var at = from ?? parent.body;
  final children = <Mp4Box>[];
  while (at < parent.end) {
    final child = readMp4Box(data, at, parent.end);
    children.add(child);
    at = child.end;
  }
  return children;
}

bool findMp4Boxes(
  Uint8List data,
  Mp4Box parent,
  String type,
  void Function(Mp4Box box) visit, [
  bool recursive = false,
]) {
  for (final child in mp4Children(data, parent)) {
    if (child.type == type) {
      visit(child);
      return true;
    }
    if (recursive && isMp4Container(child.type)) {
      if (findMp4Boxes(data, child, type, visit, true)) return true;
    }
  }
  return false;
}

Mp4Box? findMp4Box(Uint8List data, Mp4Box parent, String type, [bool recursive = false]) {
  Mp4Box? found;
  findMp4Boxes(data, parent, type, (box) => found = box, recursive);
  return found;
}

bool isMp4Container(String type) => const {
      'moov', 'trak', 'mdia', 'minf', 'stbl', 'edts', 'dinf', 'mvex', 'sinf', 'schi', 'wave',
    }.contains(type);

int readU32(Uint8List data, int at) {
  if (at < 0 || at + 4 > data.length) {
    throw const WindowsAppleStreamException('MP4 字段越界');
  }
  return (data[at] << 24) | (data[at + 1] << 16) | (data[at + 2] << 8) | data[at + 3];
}

int readU16(Uint8List data, int at) {
  if (at < 0 || at + 2 > data.length) {
    throw const WindowsAppleStreamException('MP4 字段越界');
  }
  return (data[at] << 8) | data[at + 1];
}

int readU64(Uint8List data, int at) {
  final high = readU32(data, at);
  final low = readU32(data, at + 4);
  return (high << 32) | low;
}

String readAscii(Uint8List data, int start, int length) {
  if (start < 0 || start + length > data.length) {
    throw const WindowsAppleStreamException('MP4 文本越界');
  }
  return String.fromCharCodes(data, start, start + length);
}

void writeU32(Uint8List target, int at, int value) {
  target[at] = (value >> 24) & 0xff;
  target[at + 1] = (value >> 16) & 0xff;
  target[at + 2] = (value >> 8) & 0xff;
  target[at + 3] = value & 0xff;
}

Uint8List makeMp4Box(String type, List<Uint8List> children) {
  var payload = 0;
  for (final child in children) {
    payload += child.length;
  }
  final result = Uint8List(8 + payload);
  writeU32(result, 0, result.length);
  result.setAll(4, type.codeUnits);
  var at = 8;
  for (final child in children) {
    result.setAll(at, child);
    at += child.length;
  }
  return result;
}

Uint8List boxBytes(Uint8List data, Mp4Box box) =>
    Uint8List.sublistView(data, box.start, box.end);

final class TrexTable {
  const TrexTable(this.defaultSampleDuration, this.defaultSampleSize);

  final int defaultSampleDuration;
  final int defaultSampleSize;
}

TrexTable readTrexTable(Uint8List data, Mp4Box moov) {
  final trex = findMp4Box(data, moov, 'trex');
  if (trex == null || trex.end - trex.body < 24) {
    return const TrexTable(0, 0);
  }
  return TrexTable(
    readU32(data, trex.body + 12),
    readU32(data, trex.body + 16),
  );
}

final class AppleTrackMetadata {
  const AppleTrackMetadata({
    required this.timescale,
    required this.movieTimescale,
    required this.sampleRate,
    required this.codec,
  });

  final int timescale;
  final int movieTimescale;
  final int sampleRate;
  final String codec;

  bool get isAlac => codec == 'alac';
}

final class AppleInitSegment {
  const AppleInitSegment({
    required this.ftyp,
    required this.moov,
    required this.trex,
    required this.ivSize,
    required this.metadata,
  });

  final Uint8List ftyp;
  final Uint8List moov;
  final TrexTable trex;
  final int ivSize;
  final AppleTrackMetadata metadata;
}

AppleInitSegment parseAppleInitSegment(Uint8List data) {
  final ftyp = readMp4Box(data, 0);
  if (ftyp.type != 'ftyp') {
    throw const WindowsAppleStreamException('HLS 初始化段开头不是 ftyp');
  }
  final moov = readMp4Box(data, ftyp.end);
  if (moov.type != 'moov') {
    throw const WindowsAppleStreamException('HLS 初始化段里没有 moov');
  }
  final transformed = Uint8List.fromList(_transformAppleInit(data, moov));
  final metadata = _readTrackMetadata(transformed);
  if (metadata.timescale <= 0) {
    throw const WindowsAppleStreamException('moov 缺少 mdhd timescale');
  }
  return AppleInitSegment(
    ftyp: boxBytes(data, ftyp),
    moov: transformed,
    trex: readTrexTable(data, moov),
    ivSize: _readAppleIvSize(data, moov),
    metadata: metadata,
  );
}

const List<int> _aacSampleRates = <int>[96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350];

Uint8List _descriptor(int tag, List<int> payload) {
  final bytes = <int>[tag, 0x80, 0x80, 0x80, payload.length & 0x7f, ...payload];
  return Uint8List.fromList(bytes);
}

/// 合成一份 AAC-LC 的 esds，供缺少解码配置的样本描述使用。
Uint8List _aacEsds({required int sampleRate, required int channels}) {
  var rateIndex = _aacSampleRates.indexOf(sampleRate);
  if (rateIndex < 0) {
    var best = 0;
    var distance = 1 << 30;
    for (var i = 0; i < _aacSampleRates.length; i++) {
      final diff = (_aacSampleRates[i] - sampleRate).abs();
      if (diff < distance) {
        distance = diff;
        best = i;
      }
    }
    rateIndex = best;
  }
  final channelConfig = channels >= 1 && channels <= 7 ? channels : 2;
  final audioSpecificConfig = (2 << 11) | (rateIndex << 7) | (channelConfig << 3);
  final decoderSpecific = _descriptor(5, <int>[(audioSpecificConfig >> 8) & 0xff, audioSpecificConfig & 0xff]);
  final decoderConfig = _descriptor(4, <int>[
    0x40,
    0x15,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    ...decoderSpecific,
  ]);
  final esDescriptor = _descriptor(3, <int>[0, 1, 0, ...decoderConfig]);
  final slConfig = _descriptor(6, <int>[0x02]);
  return makeMp4Box('esds', <Uint8List>[
    Uint8List.fromList(<int>[0, 0, 0, 0]),
    esDescriptor,
    slConfig,
  ]);
}

Uint8List _transformAppleInit(Uint8List data, Mp4Box box) {
  if (box.type == 'pssh') return Uint8List(0);
  if (box.type == 'sbgp' || box.type == 'sgpd') {
    if (box.end - box.body >= 8 &&
        (readAscii(data, box.body + 4, 4) == 'seam' ||
            readAscii(data, box.body + 4, 4) == 'seig')) {
      return Uint8List(0);
    }
  }
  if (box.type == 'enca' || box.type == 'encv' || box.type == 'mp4a') {
    if (box.end - box.body < 28) {
      throw const WindowsAppleStreamException('样本描述不完整');
    }
    var format = 'mp4a';
    var hasEsds = false;
    final children = <Uint8List>[boxBytes(data, Mp4Box('raw', box.body, box.body + 28, box.body, 0))];
    for (final child in mp4Children(data, box, box.body + 28)) {
      if (child.type == 'sinf') {
        final frma = findMp4Box(data, child, 'frma');
        if (frma != null && frma.end - frma.body >= 4) {
          format = readAscii(data, frma.body, 4);
        }
      } else {
        if (child.type == 'esds' || (child.type == 'wave' && findMp4Box(data, child, 'esds') != null)) {
          hasEsds = true;
        }
        children.add(_transformAppleInit(data, child));
      }
    }
    // Apple 的加密初始化段常把解码配置留在 sinf 里，转成明文样本描述后会缺 esds，
    // 播放器会直接判文件格式错误，这里按样本描述头里的采样率与声道补一份。
    if (format == 'mp4a' && !hasEsds) {
      children.add(_aacEsds(
        sampleRate: readU32(data, box.body + 24) >> 16,
        channels: readU16(data, box.body + 16),
      ));
    }
    return makeMp4Box(format, children);
  }
  if (box.type == 'stsd') {
    if (box.end - box.body < 8) {
      throw const WindowsAppleStreamException('stsd 不完整');
    }
    final entries = mp4Children(data, box, box.body + 8);
    if (entries.isEmpty) {
      throw const WindowsAppleStreamException('stsd 没有样本描述');
    }
    final header = Uint8List(8);
    header.setAll(0, boxBytes(data, Mp4Box('raw', box.body, box.body + 4, box.body, 0)));
    writeU32(header, 4, entries.length);
    final children = <Uint8List>[header];
    for (final entry in entries) {
      children.add(_transformAppleInit(data, entry));
    }
    return makeMp4Box('stsd', children);
  }
  if (isMp4Container(box.type)) {
    return makeMp4Box(
      box.type,
      mp4Children(data, box).map((child) => _transformAppleInit(data, child)).toList(),
    );
  }
  return boxBytes(data, box);
}

int _readAppleIvSize(Uint8List data, Mp4Box moov) {
  final tenc = findMp4Box(data, moov, 'tenc', true);
  if (tenc == null) return 0;
  if (tenc.end - tenc.body < 8) {
    throw const WindowsAppleStreamException('tenc 不完整');
  }
  final version = data[tenc.body];
  if (version > 0 && (data[tenc.body + 5] & 0x0f) != 0) {
    throw const WindowsAppleStreamException('暂不支持跳块加密的 Apple Music 码流');
  }
  return data[tenc.body + 7];
}

AppleTrackMetadata _readTrackMetadata(Uint8List moov) {
  final root = readMp4Box(moov, 0);
  if (root.type != 'moov') {
    throw const WindowsAppleStreamException('轨道元数据不在 moov 中');
  }
  final stsd = findMp4Box(moov, root, 'stsd', true);
  if (stsd == null || stsd.end - stsd.body < 8) {
    throw const WindowsAppleStreamException('moov 里没有 stsd');
  }
  final entries = mp4Children(moov, stsd, stsd.body + 8);
  if (entries.isEmpty) {
    throw const WindowsAppleStreamException('stsd 没有样本描述');
  }
  final entry = entries.first;
  if (entry.end - entry.body < 28) {
    throw const WindowsAppleStreamException('样本描述不完整');
  }
  final sampleRate = readU32(moov, entry.start + 32) >> 16;
  return AppleTrackMetadata(
    timescale: _readTimescale(moov, root, 'mdhd'),
    movieTimescale: _readTimescale(moov, root, 'mvhd'),
    sampleRate: sampleRate,
    codec: entry.type,
  );
}

int _readTimescale(Uint8List data, Mp4Box moov, String type) {
  final box = type == 'mvhd'
      ? mp4Children(data, moov).firstWhere(
          (child) => child.type == type,
          orElse: () => throw const WindowsAppleStreamException('moov 缺少 mvhd'),
        )
      : findMp4Box(data, moov, type, true);
  if (box == null || box.end - box.body < 1) return 0;
  final version = data[box.body];
  final at = box.body + (version == 1 ? 20 : 12);
  return readU32(data, at);
}
