import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Images kept on disk between launches. Product, banner and blog images
/// change rarely (a new upload gets a new URL), so a month is safe.
const Duration _imageStalePeriod = Duration(days: 30);

/// Most images kept on disk; the least recently used go first.
const int _maxCachedImages = 500;

/// Created on first use (it resolves the cache directory then), so tests
/// that swap in [debugUseImageCacheManager] never touch the platform.
final CacheManager _diskCache = CacheManager(
  Config(
    'bakeryImages',
    stalePeriod: _imageStalePeriod,
    maxNrOfCacheObjects: _maxCachedImages,
  ),
);

BaseCacheManager? _override;

/// The disk cache every network image in the app goes through
/// (`AppNetworkImageWidget`), so an image seen once loads from the device
/// on the next launch and offline.
BaseCacheManager get appImageCacheManager => _override ?? _diskCache;

/// Replaces [appImageCacheManager] (null restores the disk cache). Tests use
/// an in-memory one: the disk cache needs path_provider and sqflite.
@visibleForTesting
void debugUseImageCacheManager(BaseCacheManager? manager) {
  _override = manager;
}
