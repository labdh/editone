import 'dart:async';
import 'dart:math';

import 'package:core/constants.dart';
import 'package:core/enums/image_source.dart';
import 'package:core/requests/image_cdn_requests.dart';
import 'package:core/services/custom_http_file_service.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

// TODO(a): Add multiplier
class ImageCDNRepository {
  Future<ImageSource> getImageCDN() async {
    try {
      return await getImageCDNReq();
    } catch (exception) {
      return ImageSource.cloudflare;
    }
  }
}

class ImageCDNService {
  static ImageCDNService? _instance;
  static ImageSource _imageSource = ImageSource.cloudflare;
  static final CacheManager _defaultCacheManager = CustomCacheManagerFactory().getInstance();

  final int bucketSize = 50;

  ImageSource get imageSource => _imageSource;

  CacheManager get defaultCacheManager => _defaultCacheManager;

  ImageCDNService._internal();

  factory ImageCDNService() {
    _instance ??= ImageCDNService._internal();
    return _instance!;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('imageSource')) {
      final cdnTTLTimestamp = prefs.getInt('cdnTTLTimestamp') ?? DateTime.now().millisecondsSinceEpoch;
      final storedImageSource = ImageSource.fromString(prefs.getString('imageSource')!);
      if (DateTime.now().millisecondsSinceEpoch < cdnTTLTimestamp && storedImageSource != ImageSource.unknown) {
        _imageSource = storedImageSource;
        return;
      }
    }
    await setImageSourceToPrefs(prefs);
  }

  Future<void> setImageSourceToPrefs(SharedPreferences prefs) async {
    _imageSource = await ImageCDNRepository().getImageCDN();
    unawaited(prefs.setString('imageSource', _imageSource.name));
    unawaited(prefs.setInt('cdnTTLTimestamp', DateTime.now().millisecondsSinceEpoch + 7 * 24 * 60 * 60 * 1000));
  }

  String getResizedImageUrl(
    String url, {
    bool needsResize = false,
    double? resizeWidth,
    double? resizeHeight,
    double dpr = defaultDPR,
    int? minImageSize,
    int? maxImageSize,
  }) {
    var imageUrl = url;
    if (needsResize) {
      switch (_imageSource) {
        case ImageSource.cloudflare:
          imageUrl = getCloudflareResizedImageUrl(
            imageUrl,
            resizeWidth: resizeWidth,
            resizeHeight: resizeHeight,
            dpr: dpr,
            minImageSize: minImageSize,
            maxImageSize: maxImageSize,
          );
          break;
        case ImageSource.cloudinary:
          imageUrl = getCloudinaryResizedImageUrl(
            imageUrl,
            resizeWidth: resizeWidth,
            resizeHeight: resizeHeight,
            dpr: dpr,
            minImageSize: minImageSize,
            maxImageSize: maxImageSize,
          );
          break;
        case ImageSource.unknown:
          imageUrl;
      }
    }

    return imageUrl;
  }

  int getAdjustedSize(
    int size,
    int? minImageSize,
    int? maxImageSize,
  ) {
    var resizedSize = size;
    if (maxImageSize != null) {
      resizedSize = min(maxImageSize - 1, resizedSize);
    }
    if (minImageSize != null) {
      resizedSize = max(minImageSize + 1, resizedSize);
    }
    return resizedSize;
  }

  String getCloudflareResizedImageUrl(
    String url, {
    double? resizeWidth,
    double? resizeHeight,
    double dpr = defaultDPR,
    int? minImageSize,
    int? maxImageSize,
  }) {
    var modifiedUrl = url;
    if (!isCDNUsageAllowed(modifiedUrl)) {
      return modifiedUrl;
    }

    if (resizeHeight != null) {
      modifiedUrl = modifiedUrl.split('https://').last;
      modifiedUrl = 'https://dashtoon.ai/cdn-cgi/image/height=${getModifiedHeight(
        height: resizeHeight,
        dpr: dpr,
        minImageSize: minImageSize,
        maxImageSize: maxImageSize,
      )}/https://$modifiedUrl';
    } else if (resizeWidth != null) {
      modifiedUrl = modifiedUrl.split('https://').last;
      modifiedUrl = 'https://dashtoon.ai/cdn-cgi/image/width=${getModifiedWidth(
        width: resizeWidth,
        dpr: dpr,
        minImageSize: minImageSize,
        maxImageSize: maxImageSize,
      )}/https://$modifiedUrl';
    }
    return modifiedUrl;
  }

  String getCloudinaryResizedImageUrl(
    String url, {
    double? resizeWidth,
    double? resizeHeight,
    double dpr = defaultDPR,
    int? minImageSize,
    int? maxImageSize,
  }) {
    var modifiedUrl = url;
    if (!isCDNUsageAllowed(modifiedUrl)) {
      return modifiedUrl;
    }
    if (resizeHeight != null) {
      modifiedUrl = modifiedUrl.split('https://').last;
      modifiedUrl = 'https://res.cloudinary.com/ddxsr5v65/image/fetch/q_auto/c_scale,h_${getModifiedHeight(
        height: resizeHeight,
        dpr: dpr,
        maxImageSize: maxImageSize,
        minImageSize: minImageSize,
      )}/dpr_auto/https://$modifiedUrl';
    } else if (resizeWidth != null) {
      modifiedUrl = modifiedUrl.split('https://').last;
      modifiedUrl = 'https://res.cloudinary.com/ddxsr5v65/image/fetch/q_auto/c_scale,w_${getModifiedWidth(
        width: resizeWidth,
        dpr: dpr,
        maxImageSize: maxImageSize,
        minImageSize: minImageSize,
      )}/dpr_auto/https://$modifiedUrl';
    }
    return modifiedUrl;
  }

  int getModifiedWidth({
    required double width,
    double dpr = defaultDPR,
    int? minImageSize,
    int? maxImageSize,
  }) {
    final preBucketWidth = (width * dpr).toInt();
    final bucketNumber = (preBucketWidth + bucketSize - 1) ~/ bucketSize;
    final modifiedWidth = bucketNumber * bucketSize;
    return getAdjustedSize(modifiedWidth, minImageSize, maxImageSize);
  }

  int getModifiedHeight({
    required double height,
    double dpr = defaultDPR,
    int? minImageSize,
    int? maxImageSize,
  }) {
    final preBucketHeight = (height * dpr).toInt();
    final bucketNumber = (preBucketHeight + bucketSize - 1) ~/ bucketSize;
    final modifiedHeight = bucketNumber * bucketSize;
    return getAdjustedSize(modifiedHeight, minImageSize, maxImageSize);
  }

  bool isCDNUsageAllowed(String url) {
    return url.contains('content.dashtoon.ai');
  }
}

class CustomCacheManagerFactory {
  static CustomCacheManagerFactory? _instance;

  CustomCacheManagerFactory._internal();

  factory CustomCacheManagerFactory() {
    _instance ??= CustomCacheManagerFactory._internal();
    return _instance!;
  }

  CacheManager getInstance({
    String? key,
    Duration? stalePeriod,
    int? maxNrOfCacheObjects,
    bool disableHttp2 = false,
  }) {
    CustomHttpFileService.init(http2Enabled: !disableHttp2);
    final fileService = CustomHttpFileService(
      // TODO(a): Implement these functions
      onImageLoad: (url, {cacheStatus, durationInMs, http2Enabled}) {},
      onImageLoading: (url, durationInSec, http2Enabled) {},
      onImageLoadError: (url, error, stackTrace, durationInMs, http2Enabled) {},
    );
    return CacheManager(
      Config(
        key ?? 'dashtoon_reel',
        stalePeriod: stalePeriod ?? const Duration(days: 14),
        maxNrOfCacheObjects: maxNrOfCacheObjects ?? 5000,
        fileService: fileService,
      ),
    );
  }
}

extension CustomStreamedResponse on StreamedResponse {
  StreamedResponse copyWith({
    int? statusCode,
    Map<String, String>? headers,
    Stream<List<int>>? stream,
  }) {
    return StreamedResponse(
      stream ?? this.stream,
      statusCode ?? this.statusCode,
      contentLength: contentLength,
      request: request,
      headers: headers ?? this.headers,
      isRedirect: isRedirect,
      persistentConnection: persistentConnection,
      reasonPhrase: reasonPhrase,
    );
  }
}
