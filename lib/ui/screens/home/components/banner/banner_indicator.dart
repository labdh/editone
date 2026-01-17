import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';

class BannerIndicator extends StatefulWidget {
  final int count;
  final int currentIndex;
  final double circleSize;
  final double padding;

  const BannerIndicator(
      {super.key, required this.count, required this.currentIndex, this.circleSize = 8, this.padding = 3});

  @override
  State<BannerIndicator> createState() => _BannerIndicatorState();
}

class _BannerIndicatorState extends State<BannerIndicator> {
  bool isDisposed = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    isDisposed = true;
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant BannerIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  double getProgress(int index) {
    if (index < widget.currentIndex) return 1.0;
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.count,
        (index) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.padding),
            child: Container(
              height: widget.circleSize,
              width: widget.circleSize,
              decoration: BoxDecoration(
                color: index == widget.currentIndex ? AppColor.baseWhite : AppColor.baseGray,
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
          );
        },
      ),
    );
  }
}
