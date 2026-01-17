import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/models/impression.dart';
import 'package:bloc/bloc.dart';
import 'package:core/logger.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../repository/impression_repository.dart';

part 'impression_event.dart';
part 'impression_state.dart';

class ImpressionBloc extends Bloc<ImpressionEvent, ImpressionState> {
  ImpressionBloc(super.initialState) {
    on<ImpressionClickEvent>(_onImpressionClickEvent);
    on<ImpressionFlushEvent>(_onImpressionFlushEvent);
    on<ImpressionCollectEvent>(_onImpressionCollectEvent);
  }

  void _onImpressionClickEvent(ImpressionClickEvent event, Emitter<ImpressionState> emit) {
    // send event to analytics, if the state is ImpressionCollectionState
    try {
      // TODO (a) : implement impressions
      if (state is ImpressionCollectionState) {
        ImpressionRepository().sendImpressionData(
            ((state as ImpressionCollectionState).impressions..add(event.impressionDTO.toImpression())));
        if (kDebugMode) {
          print(
              'ImpressionData: ${AnalyticsEvent.impression.name} ${(state as ImpressionCollectionState).impressions.length} impressions sent');
        }
        emit(ImpressionReadyState());
        return;
      }
      emit(ImpressionReadyState());
    } catch (exception) {
      logger.w('Unable to send impressions on click event', error: exception);
    }
  }

  void _onImpressionCollectEvent(ImpressionCollectEvent event, Emitter<ImpressionState> emit) {
    // if the state is already ImpressionCollectionState, then emit state by adding the new eventData
    try {
      if (state is ImpressionCollectionState) {
        // flush the impressions if it is more than 50
        if ((state as ImpressionCollectionState).impressions.length > 50) {
          ImpressionRepository().sendImpressionData((state as ImpressionCollectionState).impressions);
          if (kDebugMode) {
            print(
                'ImpressionData: ${AnalyticsEvent.impression.name} ${(state as ImpressionCollectionState).impressions}');
          }
          emit(ImpressionCollectionState(impressions: [event.impressionDTO.toImpression()]));
          return;
        }

        // if last impression sent more than 30 seconds ago, then flush the impressions
        if ((state as ImpressionCollectionState)
                .impressions
                .last
                .timestamp
                .difference(event.impressionDTO.toImpression().timestamp)
                .inSeconds >
            30) {
          ImpressionRepository().sendImpressionData((state as ImpressionCollectionState).impressions);
          if (kDebugMode) {
            print(
                'ImpressionData: ${AnalyticsEvent.impression.name} ${(state as ImpressionCollectionState).impressions}');
          }
          emit(ImpressionCollectionState(impressions: [event.impressionDTO.toImpression()]));
          return;
        }

        // keep collecting the impressions
        emit(ImpressionCollectionState(
            impressions: (state as ImpressionCollectionState).impressions..add(event.impressionDTO.toImpression())));
        return;
      }
      emit(ImpressionCollectionState(impressions: [event.impressionDTO.toImpression()]));
    } catch (exception) {
      logger.w('Unable to collect events', error: exception);
    }
  }

  void _onImpressionFlushEvent(ImpressionFlushEvent event, Emitter<ImpressionState> emit) {
    try {
      if (state is ImpressionCollectionState) {
        ImpressionRepository().sendImpressionData((state as ImpressionCollectionState).impressions);
        if (kDebugMode) {
          print(
              'ImpressionData: ${AnalyticsEvent.impression.name} ${(state as ImpressionCollectionState).impressions}');
        }
        emit(ImpressionReadyState());
        return;
      }
      emit(ImpressionReadyState());
    } catch (exception) {
      logger.w('Unable to flush events', error: exception);
    }
  }
}
