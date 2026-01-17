import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';

class ProfileDivider extends StatelessWidget {
  const ProfileDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      width: MediaQuery.sizeOf(context).width,
      decoration: BoxDecoration(
        color: AppColor.black2,
      ),
    );
  }
}
