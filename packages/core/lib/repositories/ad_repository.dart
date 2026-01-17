import 'dart:async';

import 'package:core/models/admob.dart';
import 'package:core/requests/ads_requests.dart';

class AdRepository {
  Future<InterstitialAdsStatus> getAdsStatus() async {
    return fetchAdStatus();
  }
}
