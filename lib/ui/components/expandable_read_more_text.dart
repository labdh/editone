import 'dart:math';

import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';

class ExpandableReadMoreText extends StatefulWidget {
  final int maxTextLines;
  final String text;
  final TextStyle? style;
  final TextStyle? readMoreStyle;

  const ExpandableReadMoreText(
      {super.key, required this.maxTextLines, required this.text, this.style, this.readMoreStyle});

  @override
  State<ExpandableReadMoreText> createState() => _ExpandableReadMoreTextState();
}

class _ExpandableReadMoreTextState extends State<ExpandableReadMoreText> {
  bool _isExtended = false;

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style ?? AppText.body3.copyWith(color: AppColor.gray1);
    final readMoreTextStyle = widget.readMoreStyle ?? AppText.tags1.copyWith(color: AppColor.baseWhite);

    return LayoutBuilder(
      builder: (context, constraints) {
        int maxLines = widget.maxTextLines;
        if (_isExtended) {
          maxLines = 100;
        }
        final span = TextSpan(
          text: widget.text,
          style: textStyle,
        );
        final tp = TextPainter(
          text: span,
          maxLines: maxLines,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        return DashTouchable(
          onTap: () {
            setState(() {
              _isExtended = !_isExtended;
            });
          },
          animate: false,
          name: AnalyticsEvent.readMore,
          child: RichText(
            text: TextSpan(
              text:
                  '${widget.text.substring(0, max(0, tp.getPositionForOffset(Offset(constraints.maxWidth, tp.height)).offset - 1))}',
              style: AppText.body3.copyWith(color: AppColor.gray1),
              children: [
                (tp.didExceedMaxLines)
                    ? TextSpan(
                        text: '...Read More',
                        style: readMoreTextStyle,
                      )
                    : TextSpan(),
              ],
            ),
          ),
        );
      },
    );
  }
}
