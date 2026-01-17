import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';

class ShowTag extends StatelessWidget {
  final String tag;

  const ShowTag({super.key, required this.tag});

  @override
  Widget build(BuildContext context) {
    if (tag.isEmpty) {
      return Container();
    }

    return Container(
      margin: const EdgeInsets.only(right: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColor.baseGray,
        borderRadius: BorderRadius.circular(
          AppBorder.xs,
        ),
      ),
      child: Text(
        tag,
        style: AppText.tags1,
      ),
    );
  }
}
