import 'dart:async';
import 'dart:io';

import 'package:analytics/enums/analytics_enum.dart';
import 'package:analytics/services/analytics_service.dart';
import 'package:core/constants/app_flavour.dart';
import 'package:core/constants/app_variable.dart';
import 'package:core/logger.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/show.dart';
import 'package:core/services/firebase_remote_config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:reels/bloc/ads_cubit/ads_cubit.dart';

Future<void> initializeAdmob() async {
  bool adsMuted = FirebaseRemoteConfigService().getBool(FirebaseRemoteConfigKeys.adsMuted.name);
  await MobileAds.instance.initialize();
  await MobileAds.instance.setAppMuted(adsMuted);
}

Future<InterstitialAd?> getAd() async {
  final time = DateTime.now();
  Completer<InterstitialAd?> completer = Completer();

  final adUnitId = FlavorConfig
      .instance.variables[Platform.isAndroid ? AppVariable.androidAdUnitId.name : AppVariable.iosAdUnitId.name]
      .toString();

  InterstitialAd.load(
    adUnitId: adUnitId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) {
        AnalyticsService.instance?.sendEvent(AnalyticsEvent.adLoadTime, {
          AnalyticsTrackingProperties.duration.name: DateTime.now().difference(time).inMilliseconds,
        });
        completer.complete(ad);
      },
      onAdFailedToLoad: (error) {
        AnalyticsService.instance?.sendEvent(AnalyticsEvent.adLoadError, {
          AnalyticsTrackingProperties.adId.name: error.responseInfo?.responseId,
          AnalyticsTrackingProperties.errorCode.name: error.code,
          AnalyticsTrackingProperties.errorMessage.name: error.message,
        });
        completer.complete(null);
      },
    ),
  );

  return completer.future;
}

Future<bool> checkIfUserConsentNeeded() async {
  final completer = Completer<bool>();

  final isDev = FlavorConfig.instance.name != AppFlavour.production.name;

  ConsentRequestParameters params = ConsentRequestParameters();
  if (isDev) {
    params = ConsentRequestParameters(
      consentDebugSettings: ConsentDebugSettings(
        debugGeography: DebugGeography.debugGeographyEea,
      ),
    );
  }

  ConsentInformation.instance.requestConsentInfoUpdate(params, () async {
    completer.complete(await ConsentInformation.instance.isConsentFormAvailable() &&
        await ConsentInformation.instance.getConsentStatus() == ConsentStatus.required);
  }, (error) {
    completer.complete(false);
  });

  return completer.future;
}

Future<bool> showAdConsentForm() async {
  final completer = Completer<bool>();

  ConsentForm.loadConsentForm((consentForm) async {
    final status = await ConsentInformation.instance.getConsentStatus();
    if (status == ConsentStatus.required) {
      consentForm.show((formError) {
        completer.complete(false);
      });
    } else {
      completer.complete(false);
    }
  }, (FormError? error) {
    completer.complete(false);
  });

  return completer.future;
}

Future<bool> changePrivacyPreferences() async {
  final completer = Completer<bool>();

  ConsentInformation.instance.requestConsentInfoUpdate(ConsentRequestParameters(), () async {
    if (await ConsentInformation.instance.isConsentFormAvailable()) {
      ConsentForm.loadConsentForm((consentForm) {
        consentForm.show((formError) async {
          completer.complete(true);
        });
      }, (formError) {
        completer.complete(false);
      });
    } else {
      completer.complete(false);
    }
  }, (error) {
    completer.complete(false);
  });

  return completer.future;
}

Future<void> showDashAds({
  required BuildContext context,
  required InterstitialAd ad,
  Reel? reel,
  Show? show,
}) {
  ad.onPaidEvent = (Ad ad, double amount, PrecisionType precision, currency) {
    AnalyticsService.instance?.sendEvent(AnalyticsEvent.adPaid, {
      AnalyticsTrackingProperties.adId.name: ad.responseInfo?.responseId,
      AnalyticsTrackingProperties.showId.name: show?.id,
      AnalyticsTrackingProperties.reelId.name: reel?.id,
      AnalyticsTrackingProperties.currency.name: currency,
      AnalyticsTrackingProperties.amount.name: amount,
      AnalyticsTrackingProperties.precision.name: precision.name,
    });
  };

  ad.fullScreenContentCallback = FullScreenContentCallback(
    onAdShowedFullScreenContent: (ad) {
      AnalyticsService.instance?.sendEvent(AnalyticsEvent.adRewarded, {
        AnalyticsTrackingProperties.adId.name: ad.responseInfo?.responseId,
        AnalyticsTrackingProperties.showId.name: show?.id,
        AnalyticsTrackingProperties.reelId.name: reel?.id,
      });

      BlocProvider.of<AdsCubit>(context).adShowing();
    },
    onAdDismissedFullScreenContent: (ad) async {
      await ad.dispose();
      BlocProvider.of<AdsCubit>(context).dismissAdd();
    },
    onAdFailedToShowFullScreenContent: (ad, error) async {
      await ad.dispose();
      logger.e('Failed to show ad: $error');
      BlocProvider.of<AdsCubit>(context).adError();
    },
  );

  return ad.show();
}
