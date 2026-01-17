import '../models/show.dart';
import '../requests/show_requests.dart';

class ShowRepository {
  Future<Show> getById({required String id}) async {
    return await getShowByIdReq(id);
  }

  Future<List<Show>> getShowByClassifier({required String classifiers}) async {
    return getShowByClassifierReq(classifiers);
  }

  Future<List<Show>> getHistoryShows() async {
    return getHistoryShowsReq();
  }

  Future<Show> getNextShow(String showId) async {
    return getNextShowReq(showId);
  }
}
