import 'package:component_library/component_library.dart';
import 'package:core/enums/widget_type.dart';
import 'package:core/models/layout.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';
import 'package:reels/ui/screens/home/components/banner/banner_carousel.dart';
import 'package:reels/ui/screens/home/components/continue_reading/continue_reading.dart';
import 'package:reels/ui/screens/home/components/horizontal_ranking_view/horizontal_ranking_view.dart';
import 'package:reels/ui/screens/home/components/horizontal_scroll_view/horizontal_scroll_view.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/subscription_card.dart';
import 'package:reels/utils/subscription_utils.dart';

class LayoutElement extends StatelessWidget {
  final List<dynamic> data;
  final LayoutSubSection layoutSubSection;

  const LayoutElement({super.key, required this.data, required this.layoutSubSection});

  @override
  Widget build(BuildContext context) {
    final widgetType = layoutSubSection.widgetType;
    if (widgetType == WidgetType.banner) {
      return BannerCarousel(
        bannerContents: data.cast(),
        layoutSubSection: layoutSubSection,
      );
    } else if (widgetType == WidgetType.continueReading) {
      return ContinueReading(
        layoutSubSection: layoutSubSection,
        shows: data.cast(),
      );
    } else if (widgetType == WidgetType.horizontalScrollView) {
      return HorizontalScrollView(
        layoutSubSection: layoutSubSection,
        shows: data.cast(),
      );
    } else if (widgetType == WidgetType.horizontalRankingView) {
      return HorizontalRankingView(
        layoutSubSection: layoutSubSection,
        shows: data.cast(),
      );
    } else if (widgetType == WidgetType.subscriptionCard) {
      if (!(context.read<SubscriptionCubit>().state.customerInfo?.isActive ?? false)) {
        return Container(
          margin: EdgeInsets.only(top: AppSpacing.xxxl, bottom: AppSpacing.xxl),
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: SubscriptionCard(),
        );
      }
    }
    return Container();
  }
}
