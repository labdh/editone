import 'package:analytics/analytics.dart';
import 'package:analytics/models/analytics_data.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:visibility_detector/visibility_detector.dart';

class DashTouchable extends StatefulWidget {
  final Widget child;
  final bool trackVisibility;
  final String visibilityName;
  final bool hapticFeedback;
  final String? semanticLabel;
  final bool enableImpressionTracking;
  final bool appendEventData;
  final AnalyticsEvent name;
  final ImpressionDTO? impressionDTO;
  final Map<String, dynamic>? data;
  final void Function()? onTap;
  final void Function()? onDoubleTap;
  final bool animate;

  const DashTouchable({
    super.key,
    required this.child,
    required this.onTap,
    required this.name,
    this.data,
    this.appendEventData = true,
    this.onDoubleTap,
    this.hapticFeedback = true,
    this.enableImpressionTracking = false,
    this.visibilityName = '',
    this.semanticLabel,
    this.trackVisibility = false,
    this.animate = true,
    this.impressionDTO,
  }) : assert(
          !trackVisibility || visibilityName != '',
          'If trackVisibility is true, visibilityName must not be empty.',
        );

  @override
  State<DashTouchable> createState() => _DashTouchableState();
}

class _DashTouchableState extends State<DashTouchable> {
  bool isPressed = false;

  void press() {
    setState(() {
      isPressed = true;
    });
    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        isPressed = false;
      });
    });
  }

  Future<void> sendEvent(BuildContext context) async {
    late final Map<String, dynamic>? data;
    final contextData = DashAnalytics.of(context)?.eventData ?? {};

    data = {
      ...contextData,
      ...?widget.data,
      AnalyticsTrackingProperties.name.name: widget.name.name,
    };

    AnalyticsService.instance?.sendEvent(AnalyticsEvent.touchEvent, data);
  }

  Future<void> sendVisibilityEvent(BuildContext context) async {
    late final Map<String, dynamic>? data;
    final contextData = DashAnalytics.of(context)?.eventData ?? {};

    data = {
      ...contextData,
      ...widget.data!,
      AnalyticsTrackingProperties.name.name: widget.name.name,
    };

    AnalyticsService.instance?.sendEvent(AnalyticsEvent.touchableVisible, data);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (widget.onTap != null) {
            press();
            if (widget.hapticFeedback) HapticFeedback.mediumImpact();
            sendEvent(context);
            widget.onTap!();
          }
        },
        onDoubleTap: widget.onDoubleTap,
        child: AnimatedScale(
          duration: Duration(milliseconds: 200),
          scale: widget.animate && isPressed ? 0.9 : 1.0,
          child: widget.trackVisibility
              ? VisibilityDetector(
                  key: Key('dash-touchable-${const Uuid().v4()}'),
                  onVisibilityChanged: (visibilityInfo) {
                    if (visibilityInfo.visibleFraction == 1.0) {
                      sendVisibilityEvent(context);
                    }
                  },
                  child: Semantics(
                    label: widget.semanticLabel,
                    child: widget.child,
                  ),
                )
              : Semantics(
                  label: widget.semanticLabel,
                  child: widget.child,
                ),
        ),
      ),
    );
  }
}
