import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'folia_stage_registry.dart';
import 'folia_theme.dart';
import 'monet_background.dart';

/// Folia's built-in "monet" background, decoupled from the monet lyric
/// style (blueprint `src/components/visualizer/backgrounds/monet/entry.tsx`).
FoliaStageBackground monetStageBackground() => FoliaStageBackground(
      id: 'monet',
      label: '莫奈',
      builder: (context, stage) => _MonetBackgroundWidget(stage: stage),
    );

class _MonetBackgroundWidget extends StatefulWidget {
  const _MonetBackgroundWidget({required this.stage});

  final FoliaStageContext stage;

  @override
  State<_MonetBackgroundWidget> createState() =>
      _MonetBackgroundWidgetState();
}

class _MonetBackgroundWidgetState extends State<_MonetBackgroundWidget> {
  ui.Image? _coverUiImage;
  ui.Image? _bgUiImage;
  ImageStream? _coverStream;
  Object? _resolvedCoverKey;

  @override
  void initState() {
    super.initState();
    _resolveCover();
  }

  @override
  void didUpdateWidget(covariant _MonetBackgroundWidget old) {
    super.didUpdateWidget(old);
    if (old.stage.coverImage != widget.stage.coverImage ||
        old.stage.theme != widget.stage.theme) {
      _resolveCover();
    }
  }

  void _resolveCover() {
    final source = widget.stage.coverImage;
    if (source == null) {
      _coverUiImage = null;
      final old = _bgUiImage;
      _bgUiImage = null;
      old?.dispose();
      _resolvedCoverKey = null;
      return;
    }
    final key = (source, widget.stage.theme);
    if (key == _resolvedCoverKey) return;
    _resolvedCoverKey = key;
    // 剥掉展示用的 ResizeImage 包装，按 800px 重新解码（与 monet 样式一致）。
    ImageProvider provider = source;
    while (provider is ResizeImage) {
      provider = provider.imageProvider;
    }
    provider = ResizeImage(provider, width: 800, height: 800);
    _coverStream?.removeListener(_coverListener);
    final stream = provider.resolve(ImageConfiguration.empty);
    stream.addListener(_coverListener);
    _coverStream = stream;
  }

  late final ImageStreamListener _coverListener =
      ImageStreamListener(_onCover);

  void _onCover(ImageInfo info, bool synchronousCall) {
    if (!mounted) return;
    final cover = info.image;
    setState(() => _coverUiImage = cover);
    final theme = widget.stage.theme;
    monetBuildBackgroundImage(
      cover,
      background: theme.background,
      primary: theme.primary,
      accent: theme.accent,
      blurPx: 6,
      grayscale: 0,
      saturation: 1.05,
      wash: 0.34,
    ).then((bg) {
      if (!mounted || !identical(_coverUiImage, cover)) return;
      setState(() {
        final old = _bgUiImage;
        _bgUiImage = bg;
        old?.dispose();
      });
    });
  }

  @override
  void dispose() {
    _coverStream?.removeListener(_coverListener);
    _bgUiImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stage = widget.stage;
    return CustomPaint(
      painter: _MonetBackgroundPainter(
        bgCover: _bgUiImage,
        theme: stage.theme,
        backgroundOverlayOpacity: stage.bGroupTunings.d(
          'monet',
          'backgroundOverlayOpacity',
          0.74,
        ),
      ),
    );
  }
}

class _MonetBackgroundPainter extends CustomPainter {
  _MonetBackgroundPainter({
    required this.bgCover,
    required this.theme,
    required this.backgroundOverlayOpacity,
  });

  final ui.Image? bgCover;
  final FoliaTheme theme;
  final double backgroundOverlayOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    paintMonetBackgroundLayer(
      canvas,
      size,
      bgCover: bgCover,
      background: theme.background,
      primary: theme.primary,
      accent: theme.accent,
      backgroundOverlayOpacity: backgroundOverlayOpacity,
    );
  }

  @override
  bool shouldRepaint(covariant _MonetBackgroundPainter old) =>
      old.bgCover != bgCover ||
      old.theme != theme ||
      old.backgroundOverlayOpacity != backgroundOverlayOpacity;
}
