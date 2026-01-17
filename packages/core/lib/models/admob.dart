import 'package:equatable/equatable.dart';

class AdsStep extends Equatable {
  final int interval;
  final int frequency;

  const AdsStep({
    required this.interval,
    required this.frequency,
  });

  @override
  List<Object> get props => [interval, frequency];

  factory AdsStep.fromJson(Map<String, dynamic> json) {
    return AdsStep(
      interval: json['interval'] as int,
      frequency: json['frequency'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'interval': interval,
      'frequency': frequency,
    };
  }
}

class InterstitialAdsStatus extends Equatable {
  final List<AdsStep> adsIntervals;

  const InterstitialAdsStatus({
    required this.adsIntervals,
  });

  factory InterstitialAdsStatus.fromJson(Map<String, dynamic> json) {
    return InterstitialAdsStatus(
      adsIntervals: (json['adsIntervals'] as List).map((e) => AdsStep.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'adsIntervals': adsIntervals.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object> get props => [adsIntervals];
}

enum AdMobErrorType {
  addLoadError,
  adShowError,
}
