import 'package:flutter/material.dart';

import '../../../core/models/enums.dart';

/// Per-source badge colours (LX-style: a small solid colour chip with the
/// platform's short name). There is no app-wide source colour map — the
/// player source pill is text-only — so the colours live here, picked to
/// match each platform's brand colour.
const Map<MusicSource, Color> _sourceBadgeColors = {
  MusicSource.tx: Color(0xFF31C27C), // QQ 绿
  MusicSource.wy: Color(0xFFC20C0C), // 网易红
  MusicSource.kg: Color(0xFF0096FF), // 酷狗蓝
  MusicSource.kw: Color(0xFFFF9500), // 酷我橙
  MusicSource.mg: Color(0xFFE40077), // 咪咕品红
  MusicSource.qs: Color(0xFF262626), // 汽水黑
  MusicSource.am: Color(0xFFFA2D48), // Apple Music 红
};

/// Short badge labels, shorter than [MusicSource.label] so the chip stays
/// small on a 128px cover （网易云 → 网易， Apple Music → AM).
const Map<MusicSource, String> _sourceBadgeLabels = {
  MusicSource.tx: 'QQ',
  MusicSource.wy: '网易',
  MusicSource.kg: '酷狗',
  MusicSource.kw: '酷我',
  MusicSource.mg: '咪咕',
  MusicSource.qs: '汽水',
  MusicSource.am: 'AM',
};

/// Small LX-style platform badge for the top-left of a cover: a rounded
/// colour chip with the platform's short name in white. Renders nothing
/// for [MusicSource.all] (no platform to show).
class SourceBadge extends StatelessWidget {
  const SourceBadge({super.key, required this.source});

  final MusicSource source;

  @override
  Widget build(BuildContext context) {
    final color = _sourceBadgeColors[source];
    final label = _sourceBadgeLabels[source];
    if (color == null || label == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
