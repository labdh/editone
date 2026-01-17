import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/impression.dart';
import '../requests/impression_requests.dart';

class ImpressionRepository {
  Future<void> sendImpressionData(List<Impression> impressions) async {
    try {
      if (impressions.isEmpty) {
        return;
      }
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        return;
      }
      impressions = impressions.map((e) => e.copyWith(userId: userId)).toList();
      return await sendImpressionDataReq(impressions);
    } catch (e) {
      if (kDebugMode) {
        print('Unable to send impressions');
      }
    }
  }
}
