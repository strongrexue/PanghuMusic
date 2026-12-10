import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

import '../models.dart';
import '../spectrum_service.dart';

/// 频谱柱状可视化。消费 SpectrumService.stream；原生无数据时用
/// fallbackSpectrum 做装饰动画，仅用于可视化，不参与声音处理。
class SpectrumVisualizer extends StatefulWidget {
  const SpectrumVisualizer({
    super.key,
    this.height = 140,
    this.bandCount = 40,
    this.showLabel = true,
  });

  final double height;
  final int bandCount;
  final bool showLabel;

  @override
  State<SpectrumVisualizer> createState() => _SpectrumVisualizerState();
}

class _SpectrumVisualizerState extends State<SpectrumVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  StreamSubscription<SpectrumData>? _subscription;
  late final SpectrumService _service;
  List<double> _live = const [];
  bool _hasLiveData = false;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _tick++;
          _controller.forward(from: 0);
        }
      });
    _controller.forward();
    _service = SpectrumService(bandCount: widget.bandCount);
    _subscription = _service.stream.listen(
      (data) {
        if (!mounted) return;
        setState(() {
          _live = data.bands;
          _hasLiveData = true;
        });
      },
      onError: (_) {
        if (mounted) setState(() => _hasLiveData = false);
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SpectrumVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bandCount != widget.bandCount) setState(() {});
  }

  List<double> _fallback(int tick) {
    final source = SpectrumService.fallbackSpectrumOf(tick, widget.bandCount);
    final phase = _controller.value * 2 * math.pi;
    return [
      for (var i = 0; i < widget.bandCount; i++)
        (source[i] * (0.72 + 0.28 * math.sin(phase + i * 0.34)))
            .clamp(0.0, 1.0),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final values = _hasLiveData
                  ? _sample(_live, widget.bandCount)
                  : _fallback(_tick);
              return CustomPaint(
                painter: _SpectrumPainter(
                  values: values,
                  color: scheme.primary,
                  mutedColor: scheme.onSurfaceVariant,
                ),
                size: Size.infinite,
              );
            },
          ),
        ),
        if (widget.showLabel)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '仅可视化 · 不参与声音处理',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  static List<double> _sample(List<double> source, int count) {
    if (count <= 0) return const [];
    if (source.isEmpty) return List<double>.filled(count, 0);
    return [
      for (var i = 0; i < count; i++)
        source[(i * source.length / count).floor().clamp(0, source.length - 1)]
            .clamp(0.0, 1.0),
    ];
  }
}

class _SpectrumPainter extends CustomPainter {
  const _SpectrumPainter({
    required this.values,
    required this.color,
    required this.mutedColor,
  });

  final List<double> values;
  final Color color;
  final Color mutedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    if (width <= 0 || height <= 0 || values.isEmpty) return;
    final barWidth = width / values.length;
    final track = Paint()..color = mutedColor.withValues(alpha: 0.12);
    final bar = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final radius = math.min(barWidth * 0.35, 3.0);
    for (var i = 0; i < values.length; i++) {
      final left = i * barWidth + barWidth * 0.12;
      final top = height - height * values[i].clamp(0.03, 1.0);
      final rect = RRect.fromLTRBXY(
        left,
        top,
        left + barWidth * 0.76,
        height,
        radius,
        radius,
      );
      canvas.drawRRect(
        RRect.fromLTRBXY(left, 0, left + barWidth * 0.76, height, radius, radius),
        track,
      );
      canvas.drawRRect(rect, bar);
    }
  }

  @override
  bool shouldRepaint(covariant _SpectrumPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.mutedColor != mutedColor;
}

/// 面板中的频谱卡片：开关由 audioEffectsStoreProvider 控制，关闭时隐藏绘制。
class SpectrumVisualizerCard extends StatelessWidget {
  const SpectrumVisualizerCard({
    super.key,
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = prism.Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.graphic_eq_rounded, size: 20, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '频谱可视化',
                style: TextStyle(fontSize: 15, color: scheme.onSurface),
              ),
            ),
            prism.Switch(
              value: enabled,
              semanticLabel: '启用频谱可视化',
              onChanged: onChanged,
            ),
          ],
        ),
        if (enabled) ...[
          const SizedBox(height: 12),
          const SpectrumVisualizer(height: 120),
        ],
      ],
    );
  }
}
