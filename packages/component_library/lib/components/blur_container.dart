import 'dart:ui';

import 'package:flutter/cupertino.dart';

import '../constants/border_style.dart';
import '../constants/spacing_style.dart';

class BlurContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;
  final BoxDecoration? decoration;

  const BlurContainer({
    super.key,
    required this.child,
    this.borderRadius = AppBorder.m,
    this.decoration,
    this.blurSigma = 10,
    this.backgroundColor = const Color(0x663E3E3E),
    this.padding = const EdgeInsets.all(AppSpacing.s),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: decoration ??
              BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(borderRadius),
              ),
          child: child,
        ),
      ),
    );
  }
}
