enum ScreenName {
  homePage,
  unknown;

  String get name {
    switch (this) {
      case ScreenName.homePage:
        return 'HOME_PAGE';
      default:
        return '';
    }
  }

  static ScreenName fromString(String type) {
    switch (type) {
      case 'HOME_PAGE':
        return ScreenName.homePage;
      default:
        return unknown;
    }
  }
}
