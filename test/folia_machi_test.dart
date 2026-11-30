import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/audio_analysis.dart';
import 'package:panghu_music/features/folia/folia_envelope_approximations.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/machi_stage.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

const AudioBands _bands = AudioBands(
  bass: 0.2,
  lowMid: 0.1,
  mid: 0.4,
  vocal: 0.8,
  treble: 0.3,
);

KaraokeLyrics _lyrics({bool empty = false}) {
  if (empty) return const KaraokeLyrics([]);
  return KaraokeLyrics([
    KaraokeLyricLine(
      startMs: 1500,
      endMs: 3750,
      text: '町の灯',
      words: const [
        KaraokeWordTiming(text: '町', startMs: 1500, endMs: 2000),
        KaraokeWordTiming(text: 'の', startMs: 2000, endMs: 2500),
        KaraokeWordTiming(text: '灯', startMs: 2500, endMs: 3750),
      ],
    ),
    const KaraokeLyricLine(startMs: 4000, endMs: 6000, text: '夜を歩く'),
  ]);
}

FoliaStageContext _stage({
  Duration position = const Duration(milliseconds: 1200),
  bool playing = false,
  bool emptyLyrics = false,
  String songId = 'machi-test',
  FoliaTheme? theme,
}) =>
    FoliaStageContext(
      lyrics: _lyrics(empty: emptyLyrics),
      theme: theme ?? FoliaTheme.fallback,
      analysis: const Stream.empty(),
      songId: songId,
      positionNow: () => position,
      playingNow: () => playing,
      envelopeSource: FoliaApproxEnvelopeSource.fixed(_bands),
    );

void main() {
  group('machi 样式身份', () {
    testWidgets('id / label / builder', (tester) async {
      final style = machiStageStyle();
      expect(style.id, 'machi');
      expect(style.label, '町景');
      late BuildContext captured;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ));
      expect(
        style.builder(captured, _stage()),
        isA<MachiStageWidget>(),
      );
    });
  });

  group('machi 纯协议函数', () {
    test('machiColorHex 输出 #RRGGBB（蓝本只认 3/6 位 hex）', () {
      expect(machiColorHex(const Color(0xFF0D0D12)), '#0d0d12');
      expect(machiColorHex(const Color(0x80335577)), '#335577');
    });

    test('machiThemePayload 映射 FoliaTheme 八字段', () {
      final theme = FoliaTheme(
        background: const Color(0xFF111111),
        primary: const Color(0xFFEEEEEE),
        accent: const Color(0xFF22AA33),
        secondaryColor: const Color(0xFF445566),
        name: 'test-theme',
      );
      final payload = machiThemePayload(theme);
      expect(payload, equals(<String, dynamic>{
        'name': 'machi',
        'backgroundColor': '#111111',
        'primaryColor': '#eeeeee',
        'accentColor': '#22aa33',
        'secondaryColor': '#445566',
        'fontStyle': 'sans',
        'animationIntensity': 'normal',
        'lyricsIcons': <dynamic>[],
      }));
    });

    test('machiTuningPayload 与蓝本默认一致且每次返回新 map', () {
      final a = machiTuningPayload();
      final b = machiTuningPayload();
      expect(a, equals(b));
      expect(a, isNot(same(b)));
      expect(a['scene'], 'auto');
      expect(a['timeOfDay'], 'auto');
      expect(a['weather'], 'auto');
      expect(a['camera'], 'default');
      expect(a['motion'], isFalse);
      expect(a['simulatedBeat'], isTrue);
      expect((a['quality'] as Map)['revision'], 2);
      expect((a['views'] as Map).keys,
          equals(<String>['konbini', 'station', 'kowloon']));
      a['scene'] = 'konbini';
      expect(b['scene'], 'auto');
    });

    test('machiRenderQualityPayload 匹配 bundle 接受值', () {
      expect(machiRenderQualityPayload(), equals(<String, dynamic>{
        'scale': 1,
        'antialias': 'auto',
      }));
    });

    test('machiSongPayload 毫秒转秒并生成稳定 seed', () {
      final payload = machiSongPayload(_stage());
      final lines = payload['lines'] as List<dynamic>;
      expect(payload['seed'], isA<int>());
      expect(payload['seed'], machiSongPayload(_stage())['seed']);
      expect(payload['seed'], isNot(machiSongPayload(_stage(songId: 'other'))['seed']));
      expect(payload['isInstrumental'], isFalse);
      final first = lines.first as Map<String, dynamic>;
      expect(first['startTime'], 1.5);
      expect(first['endTime'], 3.75);
      expect(first['fullText'], '町の灯');
      expect(first['isChorus'], isFalse);
      final words = first['words'] as List<dynamic>;
      expect(words.length, 3);
      expect((words.first as Map)['startTime'], 1.5);
      expect((words.last as Map)['endTime'], 3.75);
    });

    test('machiSongPayload 空歌词对应 isInstrumental', () {
      final payload = machiSongPayload(_stage(emptyLyrics: true));
      expect(payload['lines'], isEmpty);
      expect(payload['isInstrumental'], isTrue);
    });

    test('machiAudioBandsPayload 五字段并夹取 0..1', () {
      final payload = machiAudioBandsPayload(const AudioBands(
        bass: -1,
        lowMid: 0.25,
        mid: double.nan,
        vocal: 2,
        treble: 0.75,
      ));
      expect(payload.keys,
          equals(<String>['bass', 'lowMid', 'mid', 'vocal', 'treble']));
      expect(payload['bass'], 0);
      expect(payload['lowMid'], 0.25);
      expect(payload['mid'], 0);
      expect(payload['vocal'], 1);
      expect(payload['treble'], 0.75);
    });

    test('machiPowerFromBands 优先用包络 energy，否则加权归一', () {
      final envelope = FoliaApproxEnvelopeSource.fixed(_bands)
          .sampleAt(const Duration(milliseconds: 1200));
      expect(
        machiPowerFromBands(_bands, envelope: envelope),
        closeTo(envelope.energy, 1e-12),
      );
      final expected = 0.2 * 0.3 + 0.1 * 0.15 + 0.4 * 0.15 +
          0.8 * 0.25 + 0.3 * 0.15;
      expect(machiPowerFromBands(_bands), closeTo(expected, 1e-12));
      expect(
        machiPowerFromBands(const AudioBands(
          bass: 9,
          lowMid: 9,
          mid: 9,
          vocal: 9,
          treble: 9,
        )),
        1,
      );
    });

    test('machiDispatchScript 生成可解析的 MessageEvent', () {
      final payload = <String, dynamic>{
        'type': 'machi:paused',
        'value': true,
        'quoted': "it's fine",
      };
      final script = machiDispatchScript(payload);
      expect(script, startsWith("window.dispatchEvent(new MessageEvent('message',{data:"));
      expect(script, endsWith('}));'));
      final encoded = jsonEncode(payload);
      expect(script, contains(encoded));
      final match = RegExp(r'\{data:(.*)\}\)\);$').firstMatch(script);
      expect(match, isNotNull);
      expect(jsonDecode(match!.group(1)!), equals(payload));
    });

    test('machiDispatchScript 消息类型覆盖全部宿主指令', () {
      for (final type in <String>[
        'machi:init',
        'machi:time',
        'machi:paused',
        'machi:setStaticMode',
        'machi:setShowText',
        'machi:swapSong',
        'machi:setTheme',
        'machi:setTuning',
        'machi:renderOnce',
        'machi:destroy',
      ]) {
        final script = machiDispatchScript(<String, dynamic>{'type': type});
        final match = RegExp(r'\{data:(.*)\}\)\);$').firstMatch(script);
        expect(match, isNotNull, reason: type);
        expect(jsonDecode(match!.group(1)!)['type'], type);
      }
    });
  });

  group('MachiReadyGate 状态机', () {
    test('未 ready 不发包，ready 后可发，destroy 后永久关闭', () {
      final gate = MachiReadyGate();
      expect(gate.canSend, isFalse);
      expect(gate.isReady, isFalse);
      expect(gate.isDestroyed, isFalse);
      gate.markReady();
      expect(gate.isReady, isTrue);
      expect(gate.canSend, isTrue);
      gate.markDestroyed();
      expect(gate.isDestroyed, isTrue);
      expect(gate.canSend, isFalse);
      gate.markReady();
      expect(gate.canSend, isFalse);
      gate.reset();
      expect(gate.canSend, isFalse);
      expect(gate.isDestroyed, isFalse);
    });
  });
}
