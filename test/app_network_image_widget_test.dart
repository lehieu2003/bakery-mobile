import 'package:bakery_mobile/src/core/network/image_cache_manager.dart';
import 'package:bakery_mobile/src/shared/widgets/app_network_image_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _cloudinary =
    'https://res.cloudinary.com/demo/image/upload/v1712/bakery-shop/cake.jpg';

Future<CachedNetworkImage> _pump(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );
  return tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
}

void main() {
  testWidgets('a thumbnail is fetched and decoded at its displayed size', (
    tester,
  ) async {
    final image = await _pump(
      tester,
      const AppNetworkImageWidget(url: _cloudinary, width: 52, height: 52),
    );

    // 52 × 3 px × 1.5 cover headroom = 234 → 320 bucket.
    expect(image.memCacheWidth, 320);
    expect(
      image.imageUrl,
      'https://res.cloudinary.com/demo/image/upload/c_limit,w_320,q_auto/v1712/bakery-shop/cake.jpg',
    );
  });

  testWidgets('an image filling its parent is sized from the layout', (
    tester,
  ) async {
    final image = await _pump(
      tester,
      const SizedBox(
        width: 166,
        height: 120,
        child: AppNetworkImageWidget(
          url: _cloudinary,
          width: double.infinity,
          fit: BoxFit.contain,
        ),
      ),
    );

    // contain: 166 × 3 = 498 → 640.
    expect(image.memCacheWidth, 640);
    expect(image.imageUrl, contains('/upload/c_limit,w_640,q_auto/'));
  });

  testWidgets('non-Cloudinary URLs keep their address, still decode small', (
    tester,
  ) async {
    const unsplash = 'https://images.unsplash.com/photo-1?w=800';
    final image = await _pump(
      tester,
      const AppNetworkImageWidget(url: unsplash, width: 52, height: 52),
    );

    expect(image.imageUrl, unsplash);
    expect(image.memCacheWidth, 320);
  });

  testWidgets('images share the app disk cache and appear without a fade', (
    tester,
  ) async {
    final image = await _pump(
      tester,
      const AppNetworkImageWidget(url: _cloudinary, width: 52, height: 52),
    );

    expect(image.cacheManager, same(appImageCacheManager));
    // Image.network showed a loaded image at once; keep that.
    expect(image.fadeInDuration, Duration.zero);
    expect(image.fadeOutDuration, Duration.zero);
  });
}
