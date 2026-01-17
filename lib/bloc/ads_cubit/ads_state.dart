part of 'ads_cubit.dart';

enum AdState {
  initial,
  loading,
  loaded,
  error,
  displayRequested,
  displaying,
  dismissed,
}

class AdsState extends Equatable {
  final AdState state;
  final List<InterstitialAd> ads;
  final List<AdsStep> adsIntervals;
  final InterstitialAd? currentAd;
  final List<String> adShownEntities;

  const AdsState({
    required this.state,
    required this.ads,
    required this.adsIntervals,
    required this.adShownEntities,
    this.currentAd,
  });

  @override
  List<Object> get props => [state, ads, currentAd ?? '', adsIntervals, adShownEntities];

  AdsState copyWith({
    AdState? state,
    List<InterstitialAd>? ads,
    InterstitialAd? currentAd,
    List<AdsStep>? adsIntervals,
    List<String>? adShownEntities,
  }) {
    return AdsState(
      state: state ?? this.state,
      ads: ads ?? this.ads,
      currentAd: currentAd ?? this.currentAd,
      adsIntervals: adsIntervals ?? this.adsIntervals,
      adShownEntities: adShownEntities ?? this.adShownEntities,
    );
  }
}
