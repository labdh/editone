import 'dart:async';

import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SwipeToolTip extends StatefulWidget {
  const SwipeToolTip({
    super.key,
    required this.dismissTooltip,
  });

  final Function dismissTooltip;

  @override
  State<SwipeToolTip> createState() => _SwipeToolTipState();
}

class _SwipeToolTipState extends State<SwipeToolTip> {
  Offset _offset = Offset(0, 0);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 4), () {
      if (mounted) {
        debugPrint('SwipeToolTip :: initState :: pop');
        widget.dismissTooltip();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      Future.delayed(Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          _offset = Offset(0, -0.3);
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: MediaQuery.sizeOf(context).height,
        width: MediaQuery.sizeOf(context).width,
        color: Color(0xB2000000),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSlide(
              duration: Duration(milliseconds: 600),
              offset: _offset,
              curve: Curves.fastOutSlowIn,
              child: SvgPicture.asset('assets/svg/explore/swipe_tool_tip.svg'),
              onEnd: () {
                setState(() {
                  _offset = Offset(0, 0);
                });
              },
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.s), border: Border.all(color: AppColor.baseWhite)),
              child: Text(
                'Swipe up to watch next',
                style: AppText.body3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
