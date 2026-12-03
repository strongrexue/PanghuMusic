import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/cover_image_source.dart';
import '../../../core/ui/cover_placeholder.dart';
import '../../../theme/app_motion.dart';
import '../discovery_controller.dart';

/// Decode size for a discovery playlist cover: the displayed width in
/// physical pixels, so the image stays crisp when the card grows (landscape)
/// or the device pixel ratio is high. Floored at 480 (the old fixed value)
/// so small cards keep the previous quality; capped at 1024 to bound memory.
/// The fetched URL itself still uses [discoveryPlaylistArtworkSize].
int discoveryCoverCacheSize(double displayWidth, double devicePixelRatio) {
  final physical = (displayWidth * devicePixelRatio).round();
  return physical.clamp(480, 1024);
}

class DiscoveryPlaylistCover extends StatelessWidget {
  const DiscoveryPlaylistCover({
    super.key,
    required this.url,
    required this.size,
    this.displayWidth = 240,
  });

  final String? url;
  final double size;

  /// The width the cover is displayed at, in logical pixels. The decode
  /// cache follows it (times the device pixel ratio) instead of a fixed
  /// 480px, so the cover does not go soft when the card grows in landscape
  /// or on high-DPR screens. Passed down from the card layout, which knows
  /// the width; it is a constructor value (not a LayoutBuilder read) so a
  /// Hero flight does not rebuild the image mid-flight.
  final double displayWidth;

  @override
  Widget build(BuildContext context) {
    final unavailable = CoverUnavailablePlaceholder(
      iconSize: (size * 0.9).clamp(28.0, 42.0),
    );
    final value = CoverImageSource.normalizeUrl(
      url,
      size: discoveryPlaylistArtworkSize,
    );
    if (value == null || value.isEmpty) return unavailable;
    final cacheSize = discoveryCoverCacheSize(
      displayWidth,
      MediaQuery.devicePixelRatioOf(context),
    );
    return CachedNetworkImage(
      imageUrl: value,
      httpHeaders: CoverImageSource.headersFor(value),
      memCacheWidth: cacheSize,
      memCacheHeight: cacheSize,
      fit: BoxFit.cover,
      fadeInDuration: AppMotion.medium,
      fadeOutDuration: AppMotion.short,
      placeholder: (_, _) => const CoverLoadingSkeleton(),
      errorWidget: (_, _, _) => unavailable,
    );
  }
}
