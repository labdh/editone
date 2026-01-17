import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';
import 'package:core/enums/image_source.dart';
import 'package:core/network/mimetype.dart';
import 'package:core/utils/image_utils.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

typedef OnImageLoadFunc = void Function(
  String url, {
  String? cacheStatus,
  int? durationInMs,
  bool? http2Enabled,
});

typedef OnImageLoadingFunc = void Function(
  String url,
  int durationInSec,
  bool http2Enabled,
);

typedef OnImageLoadErrorFunc = void Function(
  String url,
  Object error,
  StackTrace stackTrace,
  int? durationInMs,
  bool? http2Enabled,
);

class CustomHttpFileService extends FileService {
  static CustomHttpFileService? _instance;
  static ImageHttpClient client = ImageHttpClient();
  int loadingTimerInterval;
  int imageLoadTimeout;
  OnImageLoadFunc onImageLoad;
  OnImageLoadingFunc onImageLoading;
  OnImageLoadErrorFunc onImageLoadError;

  CustomHttpFileService._internal({
    required this.onImageLoad,
    required this.onImageLoading,
    required this.onImageLoadError,
    this.loadingTimerInterval = 5,
    this.imageLoadTimeout = 30,
  });

  factory CustomHttpFileService({
    required OnImageLoadFunc onImageLoad,
    required OnImageLoadingFunc onImageLoading,
    required OnImageLoadErrorFunc onImageLoadError,
    int loadingTimerInterval = 5,
    int imageLoadTimeout = 30,
  }) {
    _instance ??= CustomHttpFileService._internal(
      loadingTimerInterval: loadingTimerInterval,
      imageLoadTimeout: imageLoadTimeout,
      onImageLoad: onImageLoad,
      onImageLoading: onImageLoading,
      onImageLoadError: onImageLoadError,
    );
    return _instance!;
  }

  static void init({bool http2Enabled = false}) {
    client = ImageHttpClient(http2Enabled: http2Enabled);
  }

  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) async {
    final stopwatch = Stopwatch()..start();
    final timer = getImageLoadingTimer(url, stopwatch);
    try {
      return await getFileResponse(url, headers, stopwatch, timer);
    } catch (e, s) {
      logger.e('Error while loading image: $e', error: e, stackTrace: s);
      var sendEvent = true;
      if (headers?['throws-error'] == 'false') {
        sendEvent = false;
      }
      stopwatch.stop();
      timer.cancel();
      throw handleImageException(url, error: e, stackTrace: s, sendEvent: sendEvent);
    }
  }

  Future<CustomFileServiceResponse> getFileResponse(
    String url,
    Map<String, String>? headers,
    Stopwatch stopwatch,
    Timer timer,
  ) async {
    final cancelToken = CancelToken();
    late final Stream<Uint8List> contentStream;
    final timeoutTimer = Timer(Duration(seconds: imageLoadTimeout), () {
      if (cancelToken.isCancelled) return;
      cancelToken.cancel(DashException(
        'Timeout',
        dashExceptionType: DashExceptionType.timeout,
      ));
    });
    final response = await client.get(
      url,
      headers: headers,
      cancelToken: cancelToken,
    );
    contentStream = response.data!.stream.asBroadcastStream();
    final contentLength = response.headers.value(Headers.contentLengthHeader) != null
        ? int.tryParse(response.headers.value(Headers.contentLengthHeader)!)
        : null;
    final validTill = DateTime.now().add(const Duration(days: 7));
    final String fileExtension = getFileExtension(response.headers.value(Headers.contentTypeHeader));

    final outputStream = _handleStreamListening(
      contentStream: contentStream,
      url: url,
      stopwatch: stopwatch,
      imageLoadingTimer: timer,
      timeoutTimer: timeoutTimer,
      headers: response.headers,
      reqHeaders: headers,
    );
    final fileResponse = CustomFileServiceResponse(
      content: outputStream,
      contentLength: contentLength,
      statusCode: response.statusCode ?? 500,
      validTill: validTill,
      fileExtension: fileExtension,
    );
    return fileResponse;
  }

  Timer getImageLoadingTimer(String url, Stopwatch stopwatch) {
    return Timer.periodic(Duration(seconds: loadingTimerInterval), (timer) {
      onImageLoading(
        url,
        stopwatch.elapsed.inSeconds,
        ImageHttpClient.http2Enabled,
      );
    });
  }

  Stream<List<int>> _handleStreamListening({
    required Stream<Uint8List> contentStream,
    required String url,
    required Stopwatch stopwatch,
    required Timer imageLoadingTimer,
    required Timer timeoutTimer,
    required Headers headers,
    Map<String, String>? reqHeaders,
  }) {
    final controller = StreamController<List<int>>();
    contentStream.listen(
      (data) {
        controller.add(data.toList());
      },
      onError: (
        Object error,
        StackTrace stackTrace,
      ) {
        imageLoadingTimer.cancel();
        bool sendEvent = true;
        if (reqHeaders?['throws-error'] == 'false') {
          sendEvent = false;
        }

        controller.addError(
          handleImageException(
            url,
            error: error,
            stackTrace: stackTrace,
            durationInMs: stopwatch.elapsedMilliseconds,
            sendEvent: sendEvent,
          ),
        );
        controller.close();
      },
      onDone: () {
        controller.close();
        stopwatch.stop();
        imageLoadingTimer.cancel();
        timeoutTimer.cancel();
        onImageLoad(
          url,
          cacheStatus: headers['cf-cache-status']?.firstOrNull,
          durationInMs: stopwatch.elapsedMilliseconds,
          http2Enabled: ImageHttpClient.http2Enabled,
        );
      },
      cancelOnError: true,
    );
    return controller.stream;
  }

  ImageSource getImageSource(String url) {
    if (url.contains('cdn-cgi')) {
      return ImageSource.cloudflare;
    } else if (url.contains('cloudinary')) {
      return ImageSource.cloudinary;
    } else {
      return ImageSource.unknown;
    }
  }
}

class CustomFileServiceResponse implements FileServiceResponse {
  final Stream<List<int>> _content;
  final int? _contentLength;
  final int _statusCode;
  final DateTime _validTill;
  final String? _eTag;
  final String _fileExtension;

  CustomFileServiceResponse({
    required Stream<List<int>> content,
    required int statusCode,
    required DateTime validTill,
    required String fileExtension,
    int? contentLength,
    String? eTag,
  })  : _content = content,
        _statusCode = statusCode,
        _validTill = validTill,
        _fileExtension = fileExtension,
        _contentLength = contentLength,
        _eTag = eTag;

  @override
  Stream<List<int>> get content => _content;

  @override
  int? get contentLength => _contentLength;

  @override
  int get statusCode => _statusCode;

  @override
  DateTime get validTill => _validTill;

  @override
  String? get eTag => _eTag;

  @override
  String get fileExtension => _fileExtension;
}

String getFileExtension(String? contentTypeHeader) {
  var fileExtension = '';
  if (contentTypeHeader != null) {
    final contentType = ContentType.parse(contentTypeHeader);
    fileExtension = contentType.fileExtension;
  }
  return fileExtension;
}
