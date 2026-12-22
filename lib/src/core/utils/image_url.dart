import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'package:bakery_mobile/src/core/config/app_config.dart';

/// Widths (physical px) images are requested and decoded at. Rounding up to
/// a few fixed sizes keeps the number of Cloudinary variants per image (and
/// of disk/memory cache entries) small.
const List<int> imageWidthBuckets = [160, 320, 480, 640, 960, 1280, 1600];

/// `BoxFit.cover` crops: a 3:2 image filling a square box is 1.5× wider
/// than the box, so cover decodes leave this much room to stay sharp.
const double _coverHeadroom = 1.5;

/// The smallest bucket that is at least [physicalPx]; the largest bucket
/// when it is bigger than all of them.
int imageWidthBucket(double physicalPx) {
  for (final bucket in imageWidthBuckets) {
    if (bucket >= physicalPx) return bucket;
  }
  return imageWidthBuckets.last;
}

/// Width in physical px to decode (and fetch) an image shown in a
/// [width] × [height] logical box; null when the box gives no usable size,
/// so the image is decoded at its own size.
int? imageDecodeWidth({
  required double? width,
  required double? height,
  required BoxFit fit,
  required double devicePixelRatio,
}) {
  double? usable(double? value) =>
      value != null && value.isFinite && value > 0 ? value : null;
  final w = usable(width);
  final h = usable(height);

  final double? logical;
  if (fit == BoxFit.cover) {
    // Cover scales the image until it fills both sides, so the needed width
    // depends on the image's shape: bound it by the box's longer side.
    final longest = math.max(w ?? 0, h ?? 0);
    logical = longest > 0 ? longest * _coverHeadroom : null;
  } else {
    // Contain-like fits are never wider than the box.
    logical = w;
  }
  if (logical == null) return null;
  return imageWidthBucket(logical * devicePixelRatio);
}

/// Cloudinary delivery URLs look like
/// `https://res.cloudinary.com/<cloud>/image/upload/[<transformation>/][v<version>/]<public id>`.
const String _cloudinaryHost = 'res.cloudinary.com';
const String _cloudinaryImageUpload = '/image/upload/';

/// A transformation segment: comma-separated `<key>_<value>` parameters.
final RegExp _cloudinaryTransformation = RegExp(r'^[a-z]{1,4}_[^/]*$');

/// [url] asking the CDN for a copy no wider than [width] px (the largest
/// bucket when null). Only Cloudinary URLs are rewritten — uploads are
/// stored there at full camera size; other URLs are returned unchanged.
///
/// No `f_auto`: Cloudinary may answer it with AVIF, which Flutter cannot
/// decode.
String sizedImageUrl(String url, {int? width}) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host != _cloudinaryHost) return url;
  final index = url.indexOf(_cloudinaryImageUpload);
  if (index < 0) return url;

  final insertAt = index + _cloudinaryImageUpload.length;
  final firstSegment = url.substring(insertAt).split('/').first;
  if (_cloudinaryTransformation.hasMatch(firstSegment)) return url;

  final limit = width ?? imageWidthBuckets.last;
  return '${url.substring(0, insertAt)}c_limit,w_$limit,q_auto/'
      '${url.substring(insertAt)}';
}

String resolveImageUrl(String? rawUrl) {
  final raw = (rawUrl ?? '').trim();
  if (raw.isEmpty) return '';

  final base = const AppConfig().baseUrl;
  final uri = Uri.tryParse(raw);
  if (uri != null && uri.hasScheme) {
    final scheme = uri.scheme.toLowerCase();
    if (scheme == 'http' || scheme == 'https') {
      return raw;
    }
    if (scheme == 'file') {
      final filePath = uri.path.trim();
      if (filePath.isEmpty) return '';
      final normalized = filePath.startsWith('/') ? filePath : '/$filePath';
      return '$base$normalized';
    }
    return raw;
  }
  if (raw.startsWith('//')) {
    return 'https:$raw';
  }

  if (raw.startsWith('/')) {
    return '$base$raw';
  }
  return '$base/$raw';
}
