import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:bloc/bloc.dart';
import 'package:core/logger.dart';
import 'package:core/models/admob.dart';
import 'package:core/repositories/ad_repository.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:equatable/equatable.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:reels/utils/admob_util.dart';
import 'package:retry/retry.dart';

part 'ads_state.dart';

class AdsCubit extends Cubit<AdsState> {
  final adsPrefetchLimit = FirebaseRemoteConfigService().getInt(
    FirebaseRemoteConfigKeys.adsPrefetchLimit.name,
  );

  AdsCubit() : super(AdsState(state: AdState.initial, ads: [], adsIntervals: [], adShownEntities: []));

  void loadAds({
    bool forceReload = false,
  }) async {
    if (state.state == AdState.displaying && !forceReload) return;

    int numAds = (adsPrefetchLimit - state.ads.length).clamp(0, adsPrefetchLimit);

    try {
      state.currentAd?.dispose();
    } catch (e) {
      logger.i('Error disposing ad: $e');
    }

    var adsIntervals = state.adsIntervals;
    var ads = state.ads;

    if (adsIntervals.isEmpty || forceReload) {
      adsIntervals = (await AdRepository().getAdsStatus()).adsIntervals;
    }

    List<Future<InterstitialAd?>> adFutures = [];
    for (int i = 0; i < numAds; i++) {
      adFutures.add(retry(() => getAd(), maxAttempts: 3));
    }

    List<InterstitialAd?> newAds = await Future.wait(adFutures);
    ads.addAll(newAds.nonNulls.toList());

    emit(
      AdsState(
        ads: ads,
        adsIntervals: adsIntervals,
        state: AdState.loaded,
        currentAd: null,
        adShownEntities: state.adShownEntities,
      ),
    );
  }

  void showAd({
    required int sequence,
    required int startSequence,
    required String entityId,
  }) {
    if (!canShowAd(sequence: sequence, entityId: entityId, startSequence: startSequence)) return;

    if (state.ads.isEmpty) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.adNotLoaded, {
        AnalyticsTrackingProperties.error.name: 'No ads available',
      });

      loadAds();
      return;
    }

    final ads = state.ads;

    final currentAd = ads.removeAt(0);

    emit(
      state.copyWith(
        state: AdState.displayRequested,
        currentAd: currentAd,
        ads: ads,
        adShownEntities: [...state.adShownEntities, entityId],
      ),
    );
  }

  void dismissAdd() {
    try {
      state.currentAd?.dispose();
    } catch (e) {
      logger.i('Error disposing ad: $e');
    }
    emit(state.copyWith(
      state: AdState.dismissed,
      currentAd: null,
    ));

    loadAds();
  }

  void adShowing() {
    if (state.currentAd != null) emit(state.copyWith(state: AdState.displaying));
  }

  void adError() {
    emit(state.copyWith(state: AdState.error));
  }

  bool canShowAd({
    required int sequence,
    required String entityId,
    required int startSequence,
  }) {
    if (state.adShownEntities.contains(entityId)) return false;
    if (sequence == startSequence || sequence == startSequence - 1) return false;

    final steps = state.adsIntervals;

    var count = 0;
    for (var step in steps) {
      for (int i = 0; i < step.frequency; i++) {
        count += step.interval;
        if (count == sequence)
          return true;
        else if (count > sequence) return false;
      }
    }
    return false;
  }

  Future<void> updateAdIntervals() async {
    final adsIntervals = (await AdRepository().getAdsStatus()).adsIntervals;
    emit(state.copyWith(adsIntervals: adsIntervals));
  }
}
