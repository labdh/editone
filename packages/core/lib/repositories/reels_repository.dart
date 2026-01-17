import 'package:core/models/reel.dart';
import 'package:core/requests/reel_requests.dart';

class ReelsRepository {
  Future<List<Reel>> getByShowId({required String id}) async {
    return await getReelsForShow(id);
  }
}
