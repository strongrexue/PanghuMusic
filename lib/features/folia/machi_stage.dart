import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'audio_analysis.dart';
import 'folia_b_group_params.dart';
import 'folia_envelope_approximations.dart';
import 'folia_stage_registry.dart';
import 'folia_theme.dart';

// Machi (町景) — WebView/three.js stage. Only the bridge lives here; the
// engine bundle is shipped at assets/folia/machi/{machi-host.html,machi.js}
// by the parallel bundle task. Host/engine protocol follows
// _analysis/WEBVIEW_MACHI_SPEC.md and the verified bundle report; engine
// replies use the `machiBridge` JavaScript handler, host commands are
// dispatched as window 'message' events so the bundle's
// window.addEventListener('message') receives them.

/// Style identity — zh label from zh-CN.ts:1990 (machi 町景).
FoliaStageStyle machiStageStyle() => FoliaStageStyle(
      id: 'machi',
      label: '町景',
      builder: (context, stage) => MachiStageWidget(stage: stage),
    );

const String machiBridgeHandler = 'machiBridge';
const String machiVirtualHost = 'machi.local';
const String _machiHtmlPath = 'assets/folia/machi/machi-host.html';
const String _machiJsPath = 'assets/folia/machi/machi.js';
const String _machiStartUrl = 'https://$machiVirtualHost/machi-host.html';

/// Fallback after this long without `machi:ready` (the WebView/canvas
/// stays hidden meanwhile to cover the 60–90ms first frame, spec :66-69).
const Duration machiReadyTimeout = Duration(milliseconds: 5000);
const Duration _machiTick = Duration(milliseconds: 33);

/// Sends a JS `message` event with `event.data` equal to [payload] in the
/// WebView page. The bundle listens on window.addEventListener('message', …).
String machiDispatchScript(Map<String, dynamic> payload) =>
    "window.dispatchEvent(new MessageEvent('message',{data:${jsonEncode(payload)}}));";

/// #RRGGBB — the blueprint's readColor only accepts 3- or 6-digit hex
/// (colorMix.ts:26-46); an 8-digit value falls back to white.
String machiColorHex(Color color) {
  final argb = color.toARGB32().toRadixString(16).padLeft(8, '0');
  return '#${argb.substring(2)}';
}

/// FoliaTheme -> bundle theme (MACHI_BUNDLE_REPORT.md :56). Hues named
/// 'sans'/'normal' are the bundle defaults; wordColors are intentionally
/// left to the shared subtitle layer on the Flutter side.
Map<String, dynamic> machiThemePayload(FoliaTheme theme) => <String, dynamic>{
      'name': 'machi',
      'backgroundColor': machiColorHex(theme.background),
      'primaryColor': machiColorHex(theme.primary),
      'accentColor': machiColorHex(theme.accent),
      'secondaryColor': machiColorHex(theme.secondaryColor),
      'fontStyle': 'sans',
      'animationIntensity': 'normal',
      'lyricsIcons': <dynamic>[],
    };

/// Blueprint DEFAULT_MACHI_TUNING (machi/types.ts:146-162). Kept as a
/// function returning a fresh map so callers can mutate per widget.
Map<String, dynamic> machiTuningPayload([FoliaBGroupTunings? tunings]) {
  final t = tunings ?? FoliaBGroupTunings.defaults;
  const String style = 'machi';
  Map<String, dynamic> view(String id) => <String, dynamic>{
        'azimuth': t.d(style, 'views.$id.azimuth', 0),
        'elevation': t.d(style, 'views.$id.elevation', 0),
        'zoom': t.d(style, 'views.$id.zoom', 1),
        'panX': 0,
        'panZ': 0,
      };
  return <String, dynamic>{
    'scene': t.s(style, 'scene', 'auto'),
    'timeOfDay': t.s(style, 'timeOfDay', 'auto'),
    'weather': t.s(style, 'weather', 'auto'),
    'camera': t.s(style, 'camera', 'default'),
    'views': <String, dynamic>{
      'konbini': view('konbini'),
      'station': view('station'),
      'kowloon': view('kowloon'),
    },
    'motion': t.b(style, 'motion', false),
    'motionSpeed': t.d(style, 'motionSpeed', 1),
    // schema 存的是档位字符串（'8'），引擎读数值；按档位表转换，默认保持 8。
    'aperture': switch (t.s(style, 'aperture', '8')) {
      '1.4' => 1.4,
      '2' => 2.0,
      '2.8' => 2.8,
      '4' => 4.0,
      '5.6' => 5.6,
      '11' => 11.0,
      '16' => 16.0,
      _ => 8.0,
    },
    'dof': t.d(style, 'dof', 1),
    'dofRange': t.d(style, 'dofRange', 1),
    'tiltShift': t.d(style, 'tiltShift', 0.3),
    'focus': t.s(style, 'focus', 'center'),
    'focusOffset': t.d(style, 'focusOffset', 0),
    'simulatedBeat': t.b(style, 'simulatedBeat', true),
    'quality': <String, dynamic>{
      // schema 存的是档位字符串，引擎读数值；'global' 保持跟随全局。
      'renderScale': switch (t.s(style, 'quality.renderScale', 'global')) {
        '1' => 1.0,
        '0.75' => 0.75,
        '0.5' => 0.5,
        _ => 'global',
      },
      'antialias': t.s(style, 'quality.antialias', 'global'),
      'shadows': t.s(style, 'quality.shadows', 'high'),
      'reflections': t.s(style, 'quality.reflections', 'high'),
      'glow': t.b(style, 'quality.glow', true),
      'adaptive': true,
      'revision': 2,
    },
  };
}

/// Bundle renderQuality shape (MACHI_BUNDLE_REPORT.md :58): scale 1 is a
/// valid value and antialias 'auto' lets the engine pick its own path.
Map<String, dynamic> machiRenderQualityPayload() => <String, dynamic>{
      'scale': 1,
      'antialias': 'auto',
    };

/// Blueprint Word/Line use seconds and `fullText`; Flutter lyric parser
/// stores milliseconds and `text`. KaraokeWordTiming is also milliseconds.
Map<String, dynamic> machiSongPayload(FoliaStageContext stage) {
  final lines = stage.lyrics.lines.map((line) {
    return <String, dynamic>{
      'startTime': line.startMs / 1000.0,
      'endTime': line.endMs / 1000.0,
      'fullText': line.text,
      'words': line.words
          .map((word) => <String, dynamic>{
                'text': word.text,
                'startTime': word.startMs / 1000.0,
                'endTime': word.endMs / 1000.0,
              })
          .toList(growable: false),
      'isChorus': false,
    };
  }).toList(growable: false);
  // Deterministic seed from songId, within JS 32-bit int range.
  var seed = 0;
  for (final code in stage.songId.codeUnits) {
    seed = (((seed << 5) - seed) + code) & 0x7fffffff;
  }
  return <String, dynamic>{
    'seed': seed,
    'lines': lines,
    'isInstrumental': lines.isEmpty,
    'title': stage.songId,
    'artist': '',
    'album': '',
  };
}

/// Bundle的五段频段统一归一化到 0..1。
Map<String, dynamic> machiAudioBandsPayload(AudioBands bands) =>
    <String, dynamic>{
      'bass': _clamp01(bands.bass),
      'lowMid': _clamp01(bands.lowMid),
      'mid': _clamp01(bands.mid),
      'vocal': _clamp01(bands.vocal),
      'treble': _clamp01(bands.treble),
    };

/// 0..1 的 audioPower：优先用统一包络 energy，否则从五段频段估一个。
double machiPowerFromBands(
  AudioBands bands, {
  FoliaEnvelopeSnapshot? envelope,
}) {
  if (envelope != null) {
    return _clamp01(envelope.energy);
  }
  return _clamp01(
    bands.bass * 0.3 +
        bands.lowMid * 0.15 +
        bands.mid * 0.15 +
        bands.vocal * 0.25 +
        bands.treble * 0.15,
  );
}

double _clamp01(double value) {
  if (value.isNaN) return 0;
  if (value < 0) return 0;
  if (value > 1) return 1;
  return value;
}

/// Ready gate: nothing host->engine goes out until `machi:ready` is seen.
/// A destroyed gate never sends again (used while disposing to avoid GPU
/// contention during style switching).
class MachiReadyGate {
  MachiReadyGate();

  bool _ready = false;
  bool _destroyed = false;

  bool get canSend => _ready && !_destroyed;
  bool get isReady => _ready;
  bool get isDestroyed => _destroyed;

  void markReady() {
    if (!_destroyed) _ready = true;
  }

  void markDestroyed() {
    _destroyed = true;
    _ready = false;
  }

  void reset() {
    _ready = false;
    _destroyed = false;
  }
}

class MachiStageWidget extends StatefulWidget {
  const MachiStageWidget({super.key, required this.stage});

  final FoliaStageContext stage;

  @override
  State<MachiStageWidget> createState() => _MachiStageWidgetState();
}

class _MachiStageWidgetState extends State<MachiStageWidget> {
  InAppWebViewController? _controller;
  Timer? _ticker;
  Timer? _readyTimeout;
  final MachiReadyGate _gate = MachiReadyGate();
  bool _failed = false;
  bool _disposed = false;
  AudioBands _lastBands = const AudioBands.zero();
  late final String _initialSongId;
  late final FoliaTheme _initialTheme;
  late FoliaBGroupTunings _initialTunings;
  bool _tuningDirty = false;

  @override
  void initState() {
    _initialSongId = widget.stage.songId;
    _initialTheme = widget.stage.theme;
    _initialTunings = widget.stage.bGroupTunings;
    super.initState();
    _readyTimeout = Timer(machiReadyTimeout, () {
      if (!_disposed && !_gate.isReady && mounted) {
        setState(() => _failed = true);
      }
    });
  }

  bool _isMachiAsset(String path) =>
      path == '/machi-host.html' || path == '/machi.js';

  Future<WebResourceResponse?> _intercept(
    InAppWebViewController controller,
    WebResourceRequest request,
  ) async {
    final uri = request.url.uriValue;
    if (uri.host != machiVirtualHost) return null;
    final path = uri.path;
    if (!_isMachiAsset(path)) return null;
    try {
      final data = await rootBundle.load(
        path == '/machi.js' ? _machiJsPath : _machiHtmlPath,
      );
      return WebResourceResponse(
        contentType: path == '/machi.js'
            ? 'text/javascript; charset=utf-8'
            : 'text/html; charset=utf-8',
        data: data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        ),
      );
    } catch (_) {
      return WebResourceResponse(
        contentType: 'text/plain; charset=utf-8',
        statusCode: 404,
        reasonPhrase: 'Not Found',
        headers: <String, String>{},
        data: utf8.encode('machi asset missing: $path'),
      );
    }
  }

  dynamic _onBridgeMessage(List<dynamic> args) {
    final raw = args.isEmpty ? null : args.first;
    final dynamic decoded = raw is String ? jsonDecode(raw) : raw;
    if (decoded is! Map) return null;
    final type = decoded['type'];
    if (type is! String) return null;
    switch (type) {
      case 'machi:ready':
        _readyTimeout?.cancel();
        if (!_gate.isDestroyed) {
          _gate.markReady();
          if (_tuningDirty) {
            _tuningDirty = false;
            _sendSetTuning();
          }
          _sampleBands();
          if (mounted) setState(() {});
          // The engine only emits machi:ready *after* machi:init (see
          // machi-entry.ts init()). init is sent from onLoadStop, so do not
          // echo it here — ready merely gates the per-frame time stream.
          _startTicker();
        }
        break;
      case 'machi:contextLost':
      case 'machi:error':
        // Renderer died — the placeholder covers the lost WebView surface.
        _ticker?.cancel();
        if (mounted) setState(() => _failed = true);
        break;
      case 'machi:sceneShown':
      case 'machi:degraded':
        // sceneShown hides the first-frame blank window; degraded is a
        // performance hint. Neither is required for the bridge to run.
        break;
    }
    return null;
  }

  Future<void> _send(Map<String, dynamic> payload) async {
    if (!_gate.canSend || _disposed) return;
    await _sendRaw(payload);
  }

  /// Bypasses the ready gate. Only `machi:init` (must be sent before the
  /// engine can emit `machi:ready`) and `machi:destroy` use this path.
  Future<void> _sendRaw(Map<String, dynamic> payload) async {
    if (_disposed) return;
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.evaluateJavascript(source: machiDispatchScript(payload));
    } catch (_) {
      if (mounted && !_failed) setState(() => _failed = true);
    }
  }

  Future<void> _sendInit() => _sendRaw(<String, dynamic>{
        'type': 'machi:init',
        'song': machiSongPayload(widget.stage),
        'theme': machiThemePayload(widget.stage.theme),
        'tuning': machiTuningPayload(_initialTunings),
        'renderQuality': machiRenderQualityPayload(),
        'time': widget.stage.positionNow().inMilliseconds / 1000.0,
        'audioPower': _powerNow(),
        'audioBands': machiAudioBandsPayload(_lastBands),
        'paused': !widget.stage.playingNow(),
        'staticMode': false,
        'showText': false,
        'transparent': true,
      });

  Future<void> _sendSwapSong() => _send(<String, dynamic>{
        'type': 'machi:swapSong',
        'song': machiSongPayload(widget.stage),
      });

  Future<void> _sendSetTheme() => _send(<String, dynamic>{
        'type': 'machi:setTheme',
        'theme': machiThemePayload(widget.stage.theme),
      });

  Future<void> _sendSetTuning() => _send(<String, dynamic>{
        'type': 'machi:setTuning',
        'tuning': machiTuningPayload(_initialTunings),
      });

  double _powerNow() {
    final envelope = widget.stage.envelopeSource?.sampleAt(
      widget.stage.positionNow(),
    );
    return machiPowerFromBands(_lastBands, envelope: envelope);
  }

  void _sendTime() {
    final position = widget.stage.positionNow();
    _send(<String, dynamic>{
      'type': 'machi:time',
      'time': position.inMilliseconds / 1000.0,
      'audioPower': _powerNow(),
      'audioBands': machiAudioBandsPayload(_lastBands),
    });
  }

  void _sampleBands() {
    final position = widget.stage.positionNow();
    final envelope = widget.stage.envelopeSource?.sampleAt(position);
    final bands = envelope != null
        ? AudioBands(
            bass: envelope.bass,
            lowMid: envelope.drums,
            mid: envelope.other,
            vocal: envelope.vocals,
            treble: envelope.brightness,
          )
        : const AudioBands.zero();
    _lastBands = bands;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(_machiTick, (_) {
      if (!_gate.canSend || _disposed) return;
      _sampleBands();
      _sendTime();
    });
  }

  Widget _fallback() => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFF0B1020), Color(0xFF302044)],
          ),
        ),
        child: const Center(
          child: Text(
            '町景暂不可用',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ),
      );

  @override
  void didUpdateWidget(covariant MachiStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.stage.songId != _initialSongId) {
      _initialSongId = widget.stage.songId;
      _sendSwapSong();
    }
    if (!identical(widget.stage.theme, _initialTheme)) {
      _initialTheme = widget.stage.theme;
      _sendSetTheme();
    }
    if (widget.stage.bGroupTunings != _initialTunings) {
      _initialTunings = widget.stage.bGroupTunings;
      // init payload 已在 ready 前发出；新的取值只能在 ready 后补发，
      // 否则 _send 的 ready 门控会丢掉这一次调参。
      if (_gate.canSend) {
        _sendSetTuning();
      } else {
        _tuningDirty = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return _fallback();
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(_machiStartUrl)),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            transparentBackground: true,
            mediaPlaybackRequiresUserGesture: false,
            disableVerticalScroll: true,
            disableHorizontalScroll: true,
            supportZoom: false,
            domStorageEnabled: true,
            useWideViewPort: true,
          ),
          shouldInterceptRequest: _intercept,
          onWebViewCreated: (controller) {
            _controller = controller;
            controller.addJavaScriptHandler(
              handlerName: machiBridgeHandler,
              callback: _onBridgeMessage,
            );
          },
          onLoadStop: (controller, url) {
            // The engine emits machi:ready only after it receives machi:init.
            // Init bypasses the ready gate; ready then only gates time ticks.
            if (!_disposed && !_gate.isDestroyed) _sendInit();
          },
          onReceivedError: (controller, request, error) {
            _ticker?.cancel();
            if (mounted) setState(() => _failed = true);
          },
          onReceivedHttpError: (controller, request, response) {
            _ticker?.cancel();
            if (mounted) setState(() => _failed = true);
          },
        ),
        // Hide the canvas until first ready/scene to avoid the 60–90ms
        // blank first frame (spec :66-69, :234, :273).
        if (!_gate.isReady)
          const DecoratedBox(
            decoration: BoxDecoration(color: Color(0xFF050508)),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _readyTimeout?.cancel();
    _ticker?.cancel();
    // Best-effort destroy while the controller is still alive; removing
    // the InAppWebView below tears down the renderer either way.
    if (_gate.canSend) {
      _send(<String, dynamic>{'type': 'machi:destroy'});
    }
    _disposed = true;
    _gate.markDestroyed();
    _controller = null;
    super.dispose();
  }
}
