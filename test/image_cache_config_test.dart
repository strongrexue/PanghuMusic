import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panghu_music/core/ui/image_cache_config.dart';

void main() {
  test('image cache is bounded so decoded covers cannot grow without limit',
      () {
    TestWidgetsFlutterBinding.ensureInitialized();
    configureImageCache();
    final cache = PaintingBinding.instance.imageCache;
    expect(cache.maximumSize, ImageCacheConfig.maximumSize);
    expect(cache.maximumSizeBytes, ImageCacheConfig.maximumSizeBytes);
    expect(ImageCacheConfig.maximumSizeBytes, 64 * 1024 * 1024);
  });
}
