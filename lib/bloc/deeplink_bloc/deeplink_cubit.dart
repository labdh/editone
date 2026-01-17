import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'deeplink_state.dart';

class DeeplinkCubit extends Cubit<DeeplinkState> {
  DeeplinkCubit() : super(DeeplinkState(links: [], currentLink: null)) {
    AnalyticsService.instance?.deepLinkStream.listen((uri) {
      process(uri);
    });
  }

  void process(Uri link) {
    if (state.links.map((e) => e.path).contains(link.path)) {
      AnalyticsService.instance?.sendEvent(
        AnalyticsEvent.deepLinkOpen,
        {
          AnalyticsTrackingProperties.deepLink.name: link.toString(),
          AnalyticsTrackingProperties.repeat.name: true.toString(),
          ...link.queryParameters,
        },
      );
      return;
    }

    AnalyticsService.instance?.sendEvent(
      AnalyticsEvent.deepLinkOpen,
      {
        AnalyticsTrackingProperties.deepLink.name: link.toString(),
        AnalyticsTrackingProperties.repeat.name: false.toString(),
        ...link.queryParameters,
      },
    );

    emit(
      DeeplinkState(
        links: [...state.links, link],
        currentLink: link,
      ),
    );
  }

  void remove() {
    emit(
      DeeplinkState(
        links: state.links,
        currentLink: null,
      ),
    );
  }
}
