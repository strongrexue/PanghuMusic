import 'dart:math';

import 'package:flutter/widgets.dart';

/// Wide-screen content cap, shared with the home page: content is centered
/// at 1080px on wide screens and keeps at least [minPadding] on each side
/// below that width. Phones are unaffected — below ~1112px the padding is
/// just [minPadding], exactly like the home page.
abstract final class CenteredContent {
  /// Maximum content width on wide screens (same as the home page).
  static const double maxWidth = 1080;

  /// Horizontal padding that centers content at [maxWidth] — the same
  /// formula the home page uses: `max(minPadding, (width - 1080) / 2)`.
  static double horizontalPadding(double width, {double minPadding = 16}) =>
      max(minPadding, (width - maxWidth) / 2);
}

/// Centers [child] at [CenteredContent.maxWidth] on wide screens. Below
/// that width the child stretches edge to edge; the caller supplies the
/// side padding (e.g. the child's own Padding).
class CenteredContentBox extends StatelessWidget {
  const CenteredContentBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: CenteredContent.maxWidth),
        child: child,
      ),
    );
  }
}
