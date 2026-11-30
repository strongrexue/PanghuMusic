import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../player/lyric_parser.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';

/// Kinetic (文字PV) — the JIZURA WebView renderer. Flutter owns playback
/// time and ships the lyrics as LRC; the real engine lives entirely inside
/// assets/folia/jizura/render.html (WEBVIEW_KINETIC_SPEC.md).
FoliaStageStyle kineticStageStyle() => FoliaStageStyle(
      id: 'kinetic',
      label: '文字PV',
      builder: (context, stage) => KineticStageWidget(stage: stage),
    );

/// The 12 style keys accepted by J.FONTS/STYLES in jizura.engine.js.
const List<String> kineticValidStyles = <String>[
  'noir',
  'crimson',
  'caution',
  'magenta',
  'paper',
  'hud',
  'mint',
  'specimen',
  'transit',
  'blueprint',
  'rouge',
  'mono',
];

/// Matches the blueprint's seed (WEBVIEW_KINETIC_SPEC.md:52).
const int kKineticSeed = 20260922;
const String kKineticLang = 'zh-Hans';
const String kKineticStyle = 'noir'; // no editor panel in this build
const String kKineticAssetHost = 'appassets.androidplatform.net';
const String kKineticAssetPath = '/assets/folia/jizura/render.html';
const String kKineticHandler = 'JizuraBridge';

/// Pure conversion: [KaraokeLyrics.lines] -> LRC with one `mm:ss.xx`
/// timestamp per line; translation/roman/word timings are intentionally
/// not included (WEBVIEW_KINETIC_SPEC.md:130-142).
String kineticLrc(KaraokeLyrics lyrics) {
  final buffer = StringBuffer();
  for (final line in lyrics.lines) {
    final totalSeconds = math.max(0, line.startMs) / 1000.0;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds - minutes * 60).toStringAsFixed(2).padLeft(5, '0');
    final mm = minutes.toString().padLeft(2, '0');
    buffer.writeln('[$mm:$seconds]${line.text.trim()}');
  }
  return buffer.toString();
}

/// '#RRGGBB' from a Flutter [Color]; the engine parses only the first
/// six hex digits (jizura.engine.js:79-84).
String kineticHexColor(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

/// Only the highest-priority word colour is supported by the engine
/// (render.html:340-350). JIZURA expects an array of {word, color}.
List<Map<String, String>>? kineticWordColors(FoliaTheme theme) {
  if (theme.wordColors.isEmpty) return null;
  final wordColor = theme.wordColors.first;
  final word = wordColor.word.trim();
  if (word.isEmpty) return null;
  return <Map<String, String>>[
    <String, String>{'word': word, 'color': kineticHexColor(wordColor.color)},
  ];
}

/// Full project payload. [lrc] should come from [kineticLrc]; [songKey]
/// drives renderer resets in render.html:406-415. Kept as a pure function
/// so tests never have to launch a WebView.
Map<String, dynamic> kineticProjectPayload({
  required String lrc,
  required String songKey,
  required FoliaTheme theme,
  Map<String, dynamic>? viewport,
  String style = kKineticStyle,
}) {
  final normalizedStyle = kineticValidStyles.contains(style) ? style : kKineticStyle;
  final payload = <String, dynamic>{
    'lyrics': lrc,
    'sourceLyrics': lrc,
    'songKey': songKey,
    'style': normalizedStyle,
    'seed': kKineticSeed,
    'lang': kKineticLang,
    'colors': <String, dynamic>{
      'enabled': true,
      'accentOn': true,
      'bg': kineticHexColor(theme.background),
      'fg': kineticHexColor(theme.primary),
      'sub': kineticHexColor(theme.secondaryColor),
      'accent': kineticHexColor(theme.accent),
    },
    'fonts': <String, dynamic>{
      'display': 'gothic_black', // J.FONTS key, not a font family name
      'body': 'gothic_black',
    },
    // render.html:289-316 forces res=540/fx.koma=0/fx.onTwos=false.
  };
  final wordColors = kineticWordColors(theme);
  if (wordColors != null) payload['wordColors'] = wordColors;
  if (viewport != null && viewport.isNotEmpty) payload['viewport'] = viewport;
  return payload;
}

/// Signature used to suppress duplicate project sends. Lyrics, song, style
/// and colours are the only inputs that change this build's project.
String kineticProjectSignature(Map<String, dynamic> payload) {
  final colors = payload['colors'];
  final wordColors = payload['wordColors'];
  return jsonEncode(<dynamic>[
    payload['songKey'],
    payload['lyrics'],
    payload['style'],
    payload['seed'],
    payload['lang'],
    colors,
    wordColors,
    payload['viewport'],
  ]);
}

/// Native -> engine message envelope (render.html:402: data.target).
String kineticEngineMessage(String type, Map<String, dynamic> body) =>
    jsonEncode(<String, dynamic>{
      'target': 'jizura-render',
      'type': type,
      ...body,
    });

/// JS injected at document start. render.html posts every engine message
/// to window.parent; inside InAppWebView parent === window. flutter_inappwebview
/// 6.1.5 exposes only window.flutter_inappwebview.callHandler, so define
/// window.JizuraBridge.postMessage as that bridge and forward messages.
String kineticBridgeScript({bool debug = false}) => '''
(() => {
  const send = (data) => {
    try { window.flutter_inappwebview.callHandler('$kKineticHandler', JSON.stringify(data)); } catch (_) {}
  };
  window.JizuraBridge = {
    postMessage: send,
    sendToHost: send,
    onMessage: null,
  };
  window.addEventListener('message', (e) => {
    const d = e && e.data;
    if (d && d.source === 'jizura-render') send(d);
  }, true);
  ${debug ? "console.log('[kinetic] bridge ready');" : ''}
})();
''';

/// JS that dispatches a native message into the page's `message` listener
/// (render.html:402-404). [json] must already be a kineticEngineMessage.
String kineticDispatchScript(String json) {
  final safe = jsonEncode(json);
  return "window.dispatchEvent(new MessageEvent('message',{data:JSON.parse($safe)}));";
}

class KineticStageWidget extends StatefulWidget {
  const KineticStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<KineticStageWidget> createState() => _KineticStageState();
}

class _KineticStageState extends State<KineticStageWidget>
    with AutomaticKeepAliveClientMixin {
  InAppWebViewController? _controller;
  String? _lastSignature;
  int _lastSeekLine = -1;
  bool _lastPlaying = false;
  bool _pageReady = false;
  bool _engineReady = false;
  bool _disposed = false;
  Timer? _handshake;
  Timer? _engineTimer;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _disposed = true;
    _handshake?.cancel();
    _engineTimer?.cancel();
    final controller = _controller;
    if (controller != null) {
      unawaited(_sendToEngine(controller, kineticEngineMessage('dispose', const {})));
    }
    _controller = null;
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant KineticStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.songId != widget.stage.songId) {
      _lastSignature = null;
      _lastSeekLine = -1;
      if (_pageReady) _sendProject(force: true);
    }
  }

  Map<String, dynamic> _viewportPayload() => <String, dynamic>{
        'width': math.max(1, MediaQuery.sizeOf(context).width.round()),
        'height': math.max(1, MediaQuery.sizeOf(context).height.round()),
        'dpr': MediaQuery.devicePixelRatioOf(context),
      };

  Future<void> _sendToEngine(InAppWebViewController controller, String json) async {
    if (_disposed) return;
    try {
      await controller.evaluateJavascript(source: kineticDispatchScript(json));
    } catch (_) {
      // WebView not ready yet; the handshake resend covers this.
    }
  }

  void _sendFrameRate() {
    final controller = _controller;
    if (controller == null || !_pageReady) return;
    unawaited(_sendToEngine(
      controller,
      kineticEngineMessage('frameRate', <String, dynamic>{'frameCap': 'off'}),
    ));
  }

  void _sendProject({bool force = false}) {
    final controller = _controller;
    if (controller == null || !_pageReady) return;
    final stage = widget.stage;
    final lrc = kineticLrc(stage.lyrics);
    final payload = kineticProjectPayload(
      lrc: lrc,
      songKey: stage.songId,
      theme: stage.theme,
    );
    final signature = kineticProjectSignature(payload);
    if (!force && signature == _lastSignature) return;
    _lastSignature = signature;
    final positionMs = stage.positionNow().inMilliseconds;
    _lastSeekLine = _lineAt(positionMs);
    _lastPlaying = stage.playingNow();
    unawaited(_sendToEngine(
      controller,
      kineticEngineMessage('project', <String, dynamic>{
        'songKey': stage.songId,
        'project': payload,
        'viewport': _viewportPayload(),
        'time': positionMs / 1000.0,
        'playing': _lastPlaying,
        'frameCap': 'off',
      }),
    ));
    _sendFrameRate();
  }

  int _lineAt(int positionMs) {
    final lines = widget.stage.lyrics.lines;
    for (var i = lines.length - 1; i >= 0; i--) {
      if (positionMs >= lines[i].startMs) return i;
    }
    return -1;
  }

  /// Seek only on line crossing / playback toggle (spec §5.2), never per
  /// frame. The engine advances its own clock between seeks.
  void _syncPlayback() {
    final controller = _controller;
    if (controller == null || !_pageReady) return;
    final stage = widget.stage;
    final positionMs = stage.positionNow().inMilliseconds;
    final line = _lineAt(positionMs);
    final playing = stage.playingNow();
    if (line == _lastSeekLine && playing == _lastPlaying) return;
    _lastSeekLine = line;
    _lastPlaying = playing;
    unawaited(_sendToEngine(
      controller,
      kineticEngineMessage('seek', <String, dynamic>{
        'time': positionMs / 1000.0,
        'playing': playing,
      }),
    ));
  }

  void _onEngineMessage(List<dynamic>? args) {
    if (_disposed || args == null || args.isEmpty) return;
    Object? decoded;
    try {
      decoded = jsonDecode(args.first as String);
    } catch (_) {
      return;
    }
    if (decoded is! Map) return;
    final type = decoded['type'] as String?;
    if (type == 'error') {
      debugPrint('[kinetic] ${decoded['reason']}');
      return;
    }
    if (type != 'boot' && type != 'ready') return;
    _engineReady = true;
    _handshake?.cancel();
  }

  void _beginHandshake() {
    _handshake?.cancel();
    _engineReady = false;
    _sendProject(force: true);
    _handshake = Timer.periodic(const Duration(milliseconds: 300), (_) {
      if (_engineReady) {
        _handshake?.cancel();
        return;
      }
      _sendProject(force: true);
    });
    Future<void>.delayed(const Duration(seconds: 8), () {
      if (!_disposed) _handshake?.cancel();
    });
  }

  void _startClock() {
    _engineTimer?.cancel();
    _lastSeekLine = _lineAt(widget.stage.positionNow().inMilliseconds);
    _lastPlaying = widget.stage.playingNow();
    _engineTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (_disposed || !_pageReady) return;
      _syncPlayback();
    });
  }

  void _onWebViewCreated(InAppWebViewController controller) {
    _controller = controller;
    controller.addJavaScriptHandler(
      handlerName: kKineticHandler,
      callback: _onEngineMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // AutomaticKeepAliveClientMixin
    return InAppWebView(
      initialUrlRequest: URLRequest(
        url: WebUri('https://$kKineticAssetHost$kKineticAssetPath'),
      ),
      initialUserScripts: UnmodifiableListView<UserScript>(<UserScript>[
        UserScript(
          source: kineticBridgeScript(debug: kDebugMode),
          injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
          allowedOriginRules: const <String>{'*'},
        ),
      ]),
      initialSettings: InAppWebViewSettings(
        webViewAssetLoader: WebViewAssetLoader(
          domain: kKineticAssetHost,
          pathHandlers: <PlatformPathHandler>[
            AssetsPathHandler(path: '/assets/'),
          ],
        ),
        transparentBackground: true,
        javaScriptEnabled: true,
      ),
      onWebViewCreated: _onWebViewCreated,
      onLoadStop: (controller, url) {
        _pageReady = true;
        _beginHandshake();
        _startClock();
      },
    );
  }
}
