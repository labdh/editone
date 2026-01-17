import 'package:analytics/analytics.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/show.dart';

Map<String, dynamic> getEventData({
  String? source,
  int? xPos,
  int? yPos,
  Show? show,
  Reel? reel,
  Map<String, dynamic>? properties,
}) {
  Map<String, dynamic> data = {...?properties};
  if (source != null) data[AnalyticsTrackingProperties.source.name] = source;

  if (xPos != null) {
    data[AnalyticsTrackingProperties.xPos.name] = xPos;
  }

  if (yPos != null) {
    data[AnalyticsTrackingProperties.xPos.name] = yPos;
  }

  if (show != null) {
    data[AnalyticsTrackingProperties.showId.name] = show.id;
    data[AnalyticsTrackingProperties.showName.name] = show.name;
  }

  if (reel != null) {
    data[AnalyticsTrackingProperties.reelId.name] = reel.id;
    data[AnalyticsTrackingProperties.reelName.name] = reel.name;
    data[AnalyticsTrackingProperties.reelSequence.name] = reel.sequence;
    data[AnalyticsTrackingProperties.reelSeason.name] = reel.season;
  }

  return data;
}
