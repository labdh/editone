import 'package:analytics/analytics.dart';
import 'package:analytics/bloc/impression_bloc/impression_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../models/analytics_data.dart';

class DashImpression extends StatefulWidget {
  final Widget child;
  final ImpressionDTO? data;

  const DashImpression({
    super.key,
    required this.child,
    this.data,
  });

  @override
  State<DashImpression> createState() => _DashImpressionState();
}

class _DashImpressionState extends State<DashImpression> {
  final String uuid = const Uuid().v4();

  @override
  Widget build(BuildContext context) {
    final data = widget.data ?? DashAnalytics.of(context)?.impressionData;

    if (data == null) {
      return widget.child;
    }

    return VisibilityDetector(
      key: Key('${data.entityType}_${data.entityId}_$uuid'),
      onVisibilityChanged: (visibilityInfo) {
        if (visibilityInfo.visibleFraction == 1.0) {
          BlocProvider.of<ImpressionBloc>(context).add(
            ImpressionCollectEvent(
              impressionDTO: data.copyWith(
                screenName: ModalRoute.of(context)?.settings.name ?? '',
                actionType: ImpressionActionType.view,
              ),
            ),
          );
        }
      },
      child: widget.child,
    );
  }
}
