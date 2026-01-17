import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/constants.dart';
import 'package:core/services/image_cdn_service.dart';
import 'package:core/utils/image_utils.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// TODO(a): Add retry widget
class DashCachedImage extends StatefulWidget {
  final String imageUrl;
  final PlaceholderWidgetBuilder? placeholder;
  final BoxFit? fit;
  final double? dpr;
  final double? width;
  final double? height;
  final Alignment? alignment;
  final ImageWidgetBuilder? imageBuilder;
  final Duration? fadeInDuration;
  final Duration? fadeOutDuration;
  final LoadingErrorWidgetBuilder? errorWidget;
  final bool needsResize;
  final double? resizeWidth;
  final double? resizeHeight;
  final bool isRetryable;
  final String? semanticLabel;
  final int? minImageSize;
  final int? maxImageSize;

  const DashCachedImage({
    required this.imageUrl,
    super.key,
    this.fadeInDuration,
    this.fadeOutDuration,
    this.placeholder,
    this.fit,
    this.alignment,
    this.width,
    this.height,
    this.imageBuilder,
    this.errorWidget,
    this.semanticLabel,
    this.resizeWidth,
    this.resizeHeight,
    this.minImageSize,
    this.maxImageSize,
    this.isRetryable = false,
    this.dpr = defaultDPR,
    this.needsResize = false,
  }) : assert(
          !needsResize || (resizeWidth != null || resizeHeight != null),
          'resizeWidth or resizeHeight must be provided when needsResize is true',
        );

  @override
  State<DashCachedImage> createState() => _DashCachedImageState();

  static ImageProvider getImageProvider({
    required String url,
    required double dpr,
    bool needsResize = false,
    double? resizeWidth,
    double? resizeHeight,
    int? minImageSize,
    int? maxImageSize,
  }) {
    final modifiedUrl = ImageCDNService()
        .getResizedImageUrl(
          url,
          needsResize: needsResize,
          resizeWidth: resizeWidth,
          resizeHeight: resizeHeight,
          minImageSize: minImageSize,
          maxImageSize: maxImageSize,
          dpr: dpr,
        )
        .trim();

    return CachedNetworkImageProvider(
      modifiedUrl,
      errorListener: (Object exception) {
        handleImageException(
          url,
          error: exception,
          source: 'DashImageProvider',
        );
      },
    );
  }
}

class _DashCachedImageState extends State<DashCachedImage> {
  ValueNotifier<int> retryNotifier = ValueNotifier(0);

  // TODO(a): Use Remote Config
  late final maxRetryAttempt = 3;

  @override
  void dispose() {
    retryNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrl.split('https://').last.isEmpty) {
      return const ImagePlaceholder();
    }

    final modifiedUrl = ImageCDNService()
        .getResizedImageUrl(
          widget.imageUrl,
          needsResize: widget.needsResize,
          resizeWidth: widget.resizeWidth,
          resizeHeight: widget.resizeHeight,
          dpr: widget.dpr ?? MediaQuery.of(context).devicePixelRatio,
          minImageSize: widget.minImageSize,
          maxImageSize: widget.maxImageSize,
        )
        .trim();

    late final LoadingErrorWidgetBuilder errorWidget;

    errorWidget = widget.errorWidget ??
        (context, url, error) {
          return ImageErrorWidget(imageUrl: url, error: error);
        };

    return ValueListenableBuilder(
      valueListenable: retryNotifier,
      builder: (BuildContext context, int value, Widget? child) {
        return Semantics(
          label: widget.semanticLabel,
          child: CachedNetworkImage(
            cacheManager: ImageCDNService().defaultCacheManager,
            imageUrl: modifiedUrl,
            errorWidget: errorWidget,
            fit: widget.fit,
            alignment: widget.alignment ?? Alignment.center,
            placeholder: widget.placeholder ?? (context, url) => const ImagePlaceholder(),
            width: widget.width,
            height: widget.height,
            httpHeaders: widget.isRetryable ? {'throws-error': 'false'} : null,
            fadeInDuration: widget.fadeInDuration ?? const Duration(milliseconds: 200),
            fadeOutDuration: widget.fadeOutDuration,
            imageBuilder: widget.imageBuilder,
            memCacheHeight: (widget.resizeHeight != null)
                ? (widget.resizeHeight! * MediaQuery.of(context).devicePixelRatio).toInt()
                : null,
            memCacheWidth: (widget.resizeWidth != null)
                ? (widget.resizeWidth! * MediaQuery.of(context).devicePixelRatio).toInt()
                : null,
          ),
        );
      },
    );
  }
}

// TODO(a): Customize shimmer
class ImagePlaceholder extends StatelessWidget {
  final bool isCircle;

  const ImagePlaceholder({super.key, this.isCircle = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: isCircle ? const BorderRadius.all(Radius.circular(100)) : null,
      ),
      clipBehavior: isCircle ? Clip.hardEdge : Clip.none,
      child: Shimmer.fromColors(
        // TODO(a): Change the color
        baseColor: const Color(0xff252525),
        highlightColor: const Color(0xff3a3a3a),
        child: Container(
          color: Colors.black,
        ),
      ),
    );
  }
}

class ImageErrorWidget extends StatelessWidget {
  final String imageUrl;
  final Object error;

  const ImageErrorWidget({
    required this.imageUrl,
    required this.error,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Error while loading image',
        style: TextStyle(color: Colors.red),
      ),
    );
  }
}
