import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';

class TopBar extends StatelessWidget {
  final ValueNotifier<bool> visibilityNotifier;

  const TopBar({super.key, required this.visibilityNotifier});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder(
        valueListenable: visibilityNotifier,
        builder: (BuildContext context, bool value, Widget? child) {
          return AnimatedOpacity(opacity: value ? 1 : 0, duration: Duration(milliseconds: 300), child: child);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.s,
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  image: DecorationImage(
                    image: AssetImage('assets/icons/icon.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
