enum WidgetType {
  banner,
  horizontalScrollView,
  horizontalRankingView,
  continueReading,
  subscriptionCard,
  unknown;

  String get name {
    switch (this) {
      case banner:
        return 'BANNER';
      case horizontalScrollView:
        return 'HORIZONTAL_SCROLL_VIEW';
      case horizontalRankingView:
        return 'HORIZONTAL_RANKING_VIEW';
      case continueReading:
        return 'CONTINUE_READING';
      case subscriptionCard:
        return 'SUBSCRIPTION_CARD';
      default:
        return 'UNKNOWN';
    }
  }

  static WidgetType fromString(String type) {
    switch (type) {
      case 'BANNER':
        return banner;
      case 'HORIZONTAL_SCROLL_VIEW':
        return horizontalScrollView;
      case 'HORIZONTAL_RANKING_VIEW':
        return horizontalRankingView;
      case 'CONTINUE_READING':
        return continueReading;
      case 'SUBSCRIPTION_CARD':
        return subscriptionCard;
      default:
        return unknown;
    }
  }
}
