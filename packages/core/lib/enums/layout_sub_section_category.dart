enum LayoutSubSectionCategory {
  banner,
  filteredShows,
  subscriptionModule,
  unknown;

  String get name {
    switch (this) {
      case banner:
        return 'BANNER';
      case filteredShows:
        return 'FILTERED_SHOWS';
      case subscriptionModule:
        return 'SUBSCRIPTION_MODULE';
      default:
        return 'UNKNOWN';
    }
  }

  static LayoutSubSectionCategory fromString(String category) {
    switch (category) {
      case 'BANNER':
        return banner;
      case 'FILTERED_SHOWS':
        return filteredShows;
      case 'SUBSCRIPTION_MODULE':
        return subscriptionModule;
      default:
        return unknown;
    }
  }
}
