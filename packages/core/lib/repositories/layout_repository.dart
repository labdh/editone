import 'package:core/enums/screen_name.dart';
import 'package:core/models/layout.dart';
import 'package:core/requests/layout_requests.dart';

class LayoutRepository {
  static Future<Layout> getLayout() async {
    return getLayoutReq(ScreenName.homePage);
  }
}
