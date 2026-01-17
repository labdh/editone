import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';

class ShowProgressIndicator extends StatelessWidget {
  final int currentEpisode;
  final int totalEpisodes;

  const ShowProgressIndicator({super.key, required this.currentEpisode, required this.totalEpisodes});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Episode $currentEpisode',
              style: AppText.body3,
            ),
            Text(
              ' / $totalEpisodes',
              style: AppText.body3.copyWith(color: AppColor.gray1),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xxs),
        LinearProgressIndicator(currentVal: currentEpisode, totalVal: totalEpisodes),
      ],
    );
  }
}

class LinearProgressIndicator extends StatelessWidget {
  final int currentVal;
  final int totalVal;

  const LinearProgressIndicator({super.key, required this.currentVal, required this.totalVal});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColor.gray2,
      width: double.infinity,
      height: 2,
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              late final double width;
              if (totalVal == 0) {
                width = 0.0;
              } else {
                width = constraints.maxWidth * (currentVal / totalVal);
              }
              return Container(
                color: AppColor.primary,
                width: width,
                height: 2,
              );
            },
          ),
        ],
      ),
    );
  }
}
