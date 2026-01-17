enum BannerContentType {
  show,
  unknown;

  static BannerContentType fromString(String value) {
    switch (value) {
      case 'SHOW':
        return BannerContentType.show;
      default:
        return BannerContentType.unknown;
    }
  }

  String get name {
    switch (this) {
      case BannerContentType.show:
        return 'SHOW';
      default:
        return 'UNKNOWN';
    }
  }
}
