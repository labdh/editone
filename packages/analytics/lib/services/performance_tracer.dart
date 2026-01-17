import '../enums/analytics_enum.dart';
import 'analytics_service.dart';

class PerformanceTracer {
  static PerformanceTracer? instance;

  int startTime = DateTime.now().millisecondsSinceEpoch;
  Map<String, dynamic> events = {};
  List<PerformanceTraceType> completedTraces = [];

  // Factory constructor to control the creation of instances
  factory PerformanceTracer() {
    instance ??= PerformanceTracer._internal();
    return instance!;
  }

  PerformanceTracer._internal();

  void log(
    PerformanceEventType event, {
    bool flush = false,
    PerformanceTraceType traceName = PerformanceTraceType.appLoad,
    bool repeat = false,
  }) {
    final now = DateTime.now();
    events[event.name] =
        (now.millisecondsSinceEpoch - startTime) - (events.containsKey(event.name) ? events[event.name] as int : 0);

    if (flush && events.isNotEmpty) {
      if (!repeat && completedTraces.contains(traceName)) {
        events.clear();
        return;
      }

      int totalTime = now.millisecondsSinceEpoch - startTime;
      events['${traceName.name}Time'] = totalTime;
      AnalyticsService().sendEvent(AnalyticsEvent.performanceLog, events, mixpanelOnly: true);
      events.clear();
      completedTraces.add(traceName);
    }
  }
}

enum PerformanceEventType {
  analyticsInitDuration,
  homeLoadDuration,
  mainBlockDuration,
  firebaseInitDuration,
  homeLoaded,
  init,
  audioServiceDuration,
  authInitDuration,
}

enum PerformanceTraceType {
  appLoad,
  readerLoad,
  showScreenLoad,
}
