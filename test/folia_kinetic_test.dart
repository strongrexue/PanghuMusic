import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/features/folia/folia_stage_registry.dart';
import 'package:panghu_music/features/folia/folia_theme.dart';
import 'package:panghu_music/features/folia/folia_word_colors.dart';
import 'package:panghu_music/features/folia/kinetic_stage.dart';
import 'package:panghu_music/features/player/lyric_parser.dart';

KaraokeLyrics _lyrics() => KaraokeLyrics([
      const KaraokeLyricLine(startMs: 0, endMs: 2000, text: '  第一行 '),
      KaraokeLyricLine(
        startMs: 65432,
        endMs: 68000,
        text: '第二行',
        translation: 'ignored',
        words: const [
          KaraokeWordTiming(text: '第二', startMs: 65432, endMs: 66700),
        ],
      ),
      const KaraokeLyricLine(startMs: 125000, endMs: 127000, text: '第三行'),
    ]);

FoliaTheme _theme() => const FoliaTheme(
      background: Color(0xFF0D0D12),
      primary: Color(0xFFFFFFFF),
      accent: Color(0xFFFFB547),
      secondaryColor: Color(0xFF71717A),
      wordColors: [
        FoliaWordColor(word: '高亮', color: Color(0xFF00FF80)),
        FoliaWordColor(word: '次要', color: Color(0xFFFF0000)),
      ],
    );

void main() {
  group('kinetic 样式身份', () {
    testWidgets('id / label / builder', (tester) async {
      final style = kineticStageStyle();
      expect(style.id, 'kinetic');
      expect(style.label, '文字PV');
      late BuildContext captured;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ));
      final widget = style.builder(captured, _stage());
      expect(widget, isA<KineticStageWidget>());
      expect((widget as KineticStageWidget).stage.songId, 'kinetic-test');
    });
  });

  group('kinetic LRC', () {
    test('mm:ss.xx 逐行；只取 text，不含译文/字级时间', () {
      expect(kineticLrc(_lyrics()), '[00:00.00]第一行\n[01:05.43]第二行\n[02:05.00]第三行\n');
    });

    test('空歌词返回空串', () {
      expect(kineticLrc(const KaraokeLyrics([])), '');
    });

    test('负 startMs 钳到 0', () {
      final lyrics = KaraokeLyrics([
        const KaraokeLyricLine(startMs: -10, endMs: 100, text: '起'),
      ]);
      expect(kineticLrc(lyrics), '[00:00.00]起\n');
    });
  });

  group('kinetic project 构建', () {
    test('必填字段、种子、语言、颜色映射', () {
      final payload = kineticProjectPayload(
        lrc: kineticLrc(_lyrics()),
        songKey: 'song-1',
        theme: _theme(),
      );
      expect(payload['lyrics'], kineticLrc(_lyrics()));
      expect(payload['sourceLyrics'], payload['lyrics']);
      expect(payload['songKey'], 'song-1');
      expect(payload['style'], 'noir');
      expect(payload['seed'], 20260922);
      expect(payload['lang'], 'zh-Hans');
      final colors = payload['colors'] as Map<String, dynamic>;
      expect(colors['bg'], '#0D0D12');
      expect(colors['fg'], '#FFFFFF');
      expect(colors['sub'], '#71717A');
      expect(colors['accent'], '#FFB547');
      expect(colors['enabled'], true);
      expect(colors['accentOn'], true);
      final fonts = payload['fonts'] as Map<String, dynamic>;
      expect(fonts['display'], 'gothic_black');
      expect(jsonEncode(payload), isNotEmpty);
      expect(payload['songKey'], 'song-1');
      expect(payload.containsKey('plan'), isFalse);
      expect(payload.containsKey('fontPayload'), isFalse);
    });

    test('非法 style 回退到 noir；合法 12 值均接受', () {
      final payload = kineticProjectPayload(
        lrc: '',
        songKey: 'x',
        theme: _theme(),
        style: 'Arial',
      );
      expect(payload['style'], 'noir');
      for (final style in kineticValidStyles) {
        final accepted = kineticProjectPayload(
          lrc: '',
          songKey: 'x',
          theme: _theme(),
          style: style,
        );
        expect(accepted['style'], style);
      }
      expect(kineticValidStyles.length, 12);
    });

    test('wordColors 只取第一条 + viewport 可选', () {
      final payload = kineticProjectPayload(
        lrc: '',
        songKey: 'x',
        theme: _theme(),
        viewport: const {'width': 1080, 'height': 1920},
      );
      expect(payload['wordColors'], [
        {'word': '高亮', 'color': '#00FF80'}
      ]);
      expect(payload['viewport'], {'width': 1080, 'height': 1920});
      final bare = kineticProjectPayload(lrc: '', songKey: 'x', theme: const FoliaTheme(
        background: Color(0xFF000000),
        primary: Color(0xFFFFFFFF),
        accent: Color(0xFFFFFFFF),
      ));
      expect(bare.containsKey('wordColors'), isFalse);
      expect(bare.containsKey('viewport'), isFalse);
    });
  });

  group('kinetic 消息签名/派发', () {
    test('相同 project 签名一致；改歌词或歌曲则不同', () {
      final a = kineticProjectPayload(lrc: 'a', songKey: 's1', theme: _theme());
      final b = kineticProjectPayload(lrc: 'a', songKey: 's1', theme: _theme());
      final c = kineticProjectPayload(lrc: 'b', songKey: 's1', theme: _theme());
      final d = kineticProjectPayload(lrc: 'a', songKey: 's2', theme: _theme());
      expect(kineticProjectSignature(a), kineticProjectSignature(b));
      expect(kineticProjectSignature(a), isNot(kineticProjectSignature(c)));
      expect(kineticProjectSignature(a), isNot(kineticProjectSignature(d)));
    });

    test('引擎消息 target/type 正确，桥脚本含 callHandler', () {
      final json = kineticEngineMessage('seek', {'time': 1.5});
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      expect(decoded['target'], 'jizura-render');
      expect(decoded['type'], 'seek');
      expect(decoded['time'], 1.5);
      expect(kineticBridgeScript(), contains("window.flutter_inappwebview.callHandler('JizuraBridge'"));
      expect(kineticDispatchScript(json), contains("new MessageEvent('message'"));
    });
  });
}

FoliaStageContext _stage() => FoliaStageContext(
      lyrics: _lyrics(),
      theme: _theme(),
      analysis: const Stream.empty(),
      songId: 'kinetic-test',
      positionNow: () => Duration.zero,
      playingNow: () => false,
    );
