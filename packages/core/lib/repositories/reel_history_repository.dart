import 'package:core/models/show_user_history.dart';

import '../models/reel_history.dart';
import '../requests/reel_history_requests.dart';

class UserHistoryRepository {
  Future<void> update(ReelHistoryDTO history) async => await updateUserHistory(history);

  Future<List<ShowUserHistory>> fetch() async => await fetchUserHistory();
}
