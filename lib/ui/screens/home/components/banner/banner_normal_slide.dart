import 'package:analytics/components/dash_impression.dart';
import 'package:core/components/dash_cached_image.dart';
import 'package:flutter/material.dart';

class BannerNormalSlide extends StatelessWidget {
  const BannerNormalSlide({
    super.key,
    required this.screenWidth,
    required this.aspectRatio,
    required this.imageUrl,
  });

  final String imageUrl;
  final double screenWidth;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return DashImpression(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DashCachedImage(
            imageUrl: imageUrl,
            fit: BoxFit.fill,
            height: screenWidth * aspectRatio,
            width: screenWidth,
            needsResize: true,
            resizeHeight: screenWidth / aspectRatio,
          ),
        ],
      ),
    );
  }
}
