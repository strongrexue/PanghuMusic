import 'package:flutter/painting.dart';

/// Decoded-image memory budget for the whole app.
///
/// Flutter's defaults (1000 live images / 100 MB) let the decoded covers
/// of every shelf and grid the user scrolls through pile up: a 128px rail
/// cover decodes at 384px (~0.6 MB), a 640px chart cover at ~1.6 MB, and
/// the player cover at 800px (~2.6 MB, doubled during crossfade). The
/// working set (home shelves + player) is roughly 40 MB, so 64 MB holds
/// it with headroom while bounding the peak; anything beyond it is
/// re-decoded from the disk cache on revisit instead of staying resident.
class ImageCacheConfig {
  const ImageCacheConfig._();

  /// Maximum number of live decoded images.
  static const int maximumSize = 300;

  /// Maximum bytes of live decoded images (64 MiB).
  static const int maximumSizeBytes = 64 * 1024 * 1024;
}

/// Applies [ImageCacheConfig] to the global image cache. Call once at
/// startup, before the first frame decodes anything.
void configureImageCache() {
  final cache = PaintingBinding.instance.imageCache;
  cache.maximumSize = ImageCacheConfig.maximumSize;
  cache.maximumSizeBytes = ImageCacheConfig.maximumSizeBytes;
}
