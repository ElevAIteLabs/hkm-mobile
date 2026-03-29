// Add dependencies at the top if not already present
import 'dart:async';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:collection/collection.dart'; // For mapIndexed

// Custom cache manager
class CustomCacheManager {
  static const key = 'customCacheKey';
  static CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod:  Duration(days: 30), // Keep images for 30 days
      maxNrOfCacheObjects: 1000, // Support larger feeds
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}

// Memoize image sizes
Map<String, Size> _imageSizes = {};

// Modified _getImageSize using CachedNetworkImageProvider
Future<Size> _getImageSize(String imageUrl, {String? cacheKey}) async {
  if (_imageSizes.containsKey(imageUrl)) {
    print('Size cache hit for $imageUrl');
    return _imageSizes[imageUrl]!;
  }

  print('Fetching size for $imageUrl');
  final Completer<Size> completer = Completer();
  final imageProvider = CachedNetworkImageProvider(
    imageUrl,
    cacheKey: cacheKey ?? imageUrl,
    cacheManager: CustomCacheManager.instance,
  );

  final ImageStream stream = imageProvider.resolve(const ImageConfiguration());
  late final ImageStreamListener listener;

  listener = ImageStreamListener(
        (ImageInfo info, bool _) {
      if (!completer.isCompleted) {
        final size = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        completer.complete(size);
        _imageSizes[imageUrl] = size; // Cache the size
        print('Cached size for $imageUrl: $size');
      }
      stream.removeListener(listener);
    },
    onError: (dynamic error, StackTrace? stackTrace) {
      if (!completer.isCompleted) {
        completer.completeError(error ?? 'Failed to load image size');
        print('Error fetching size for $imageUrl: $error');
      }
      stream.removeListener(listener);
    },
  );

  stream.addListener(listener);
  return completer.future;
}