import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class DashBottomSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final bool showCloseButton;

  const DashBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.showCloseButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.black1,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: AppSpacing.l,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: AppSpacing.xxs,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColor.gray2,
                      borderRadius: BorderRadius.circular(AppBorder.s),
                    ),
                  ),
                ],
              ),
            ),
            if (showCloseButton)
              DashTouchable(
                onTap: () => Navigator.of(context).pop(),
                name: AnalyticsEvent.closeButton,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.s,
                    right: AppSpacing.s,
                    top: AppSpacing.s,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title != null
                          ? Flexible(
                              child: Text(
                                title! ,
                                style: AppText.heading2,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )
                          : Container(),
                      SvgPicture.asset(
                        'assets/svg/bottom-sheet-close.svg',
                        width: 30,
                        height: 30,
                      ),
                    ],
                  ),
                ),
              ),
            child,
          ],
        ),
      ),
    );
  }
}
