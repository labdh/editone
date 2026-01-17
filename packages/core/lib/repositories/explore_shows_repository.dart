import 'package:core/models/explore_show.dart';
import 'package:core/requests/show_requests.dart';

class ExploreShowsRepository {
  Future<List<ExploreShow>> getExploreShows() async {
    return getExploreShowsReq();
  }
}
