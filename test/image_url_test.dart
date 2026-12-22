import 'package:bakery_mobile/src/core/utils/image_url.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

const _cloudinary =
    'https://res.cloudinary.com/demo/image/upload/v1712/bakery-shop/cake.jpg';

void main() {
  group('imageWidthBucket', () {
    test('rounds up to the next bucket', () {
      expect(imageWidthBucket(1), 160);
      expect(imageWidthBucket(160), 160);
      expect(imageWidthBucket(161), 320);
      expect(imageWidthBucket(500), 640);
    });

    test('caps at the largest bucket', () {
      expect(imageWidthBucket(5000), imageWidthBuckets.last);
    });
  });

  group('imageDecodeWidth', () {
    test('contain: displayed width × pixel ratio, bucketed', () {
      // 166 × 3 = 498 → 640
      expect(
        imageDecodeWidth(
          width: 166,
          height: 200,
          fit: BoxFit.contain,
          devicePixelRatio: 3,
        ),
        640,
      );
    });

    test('cover: leaves room for a 3:2 image cropped into the box', () {
      // A 52×52 thumbnail at 3x: a 3:2 landscape image must be 234 px wide
      // to fill it; max(52, 52) × 3 × 1.5 = 234 → 320.
      expect(
        imageDecodeWidth(
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          devicePixelRatio: 3,
        ),
        320,
      );
    });

    test('cover with only a height still gets a width', () {
      expect(
        imageDecodeWidth(
          width: null,
          height: 100,
          fit: BoxFit.cover,
          devicePixelRatio: 2,
        ),
        320,
      );
    });

    test('unknown or unbounded width: null (decode at full size)', () {
      expect(
        imageDecodeWidth(
          width: null,
          height: null,
          fit: BoxFit.cover,
          devicePixelRatio: 3,
        ),
        isNull,
      );
      expect(
        imageDecodeWidth(
          width: double.infinity,
          height: 300,
          fit: BoxFit.contain,
          devicePixelRatio: 3,
        ),
        isNull,
      );
    });
  });

  group('sizedImageUrl', () {
    test('asks Cloudinary for a width-limited copy', () {
      expect(
        sizedImageUrl(_cloudinary, width: 640),
        'https://res.cloudinary.com/demo/image/upload/c_limit,w_640,q_auto/v1712/bakery-shop/cake.jpg',
      );
    });

    test('without a width it still caps at the largest bucket', () {
      expect(
        sizedImageUrl(_cloudinary),
        'https://res.cloudinary.com/demo/image/upload/c_limit,w_${imageWidthBuckets.last},q_auto/v1712/bakery-shop/cake.jpg',
      );
    });

    test('a URL without a version segment works too', () {
      expect(
        sizedImageUrl(
          'https://res.cloudinary.com/demo/image/upload/bakery-shop/cake.jpg',
          width: 320,
        ),
        'https://res.cloudinary.com/demo/image/upload/c_limit,w_320,q_auto/bakery-shop/cake.jpg',
      );
    });

    test('leaves a URL that already has a transformation alone', () {
      const transformed =
          'https://res.cloudinary.com/demo/image/upload/c_fill,w_200/v1712/cake.jpg';
      expect(sizedImageUrl(transformed, width: 640), transformed);
    });

    test('leaves other hosts and relative paths alone', () {
      const unsplash =
          'https://images.unsplash.com/photo-1?auto=format&fit=crop&w=800';
      expect(sizedImageUrl(unsplash, width: 320), unsplash);
      expect(
        sizedImageUrl('https://bakery.example/images/cake-1.jpg', width: 320),
        'https://bakery.example/images/cake-1.jpg',
      );
      expect(sizedImageUrl('', width: 320), '');
    });

    test('a Cloudinary video or raw URL is not touched', () {
      const video =
          'https://res.cloudinary.com/demo/video/upload/v1712/clip.mp4';
      expect(sizedImageUrl(video, width: 320), video);
    });
  });
}
