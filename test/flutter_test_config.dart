import 'dart:async';

import 'package:bakery_mobile/src/core/network/image_cache_manager.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Runs before every test file in test/ (flutter_test convention).
///
/// Network images go through a disk cache backed by path_provider and
/// sqflite, which have no platform side in tests: keep the cache in memory.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  debugUseImageCacheManager(
    CacheManager(
      Config(
        'test-images',
        repo: NonStoringObjectProvider(),
        fileSystem: MemoryCacheSystem(),
      ),
    ),
  );
  await testMain();
}
