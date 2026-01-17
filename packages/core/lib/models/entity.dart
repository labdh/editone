enum EntityType {
  reel,
  show,
  dashcash,
  bannerContent,
  product,
  subscriptionCard,
  unknown;

  @override
  String toString() {
    switch (this) {
      case EntityType.reel:
        return 'REEL';
      case EntityType.show:
        return 'SHOW';
      case EntityType.dashcash:
        return 'DASHCASH';
      case EntityType.product:
        return 'PRODUCT';
      case EntityType.bannerContent:
        return 'BANNER_CONTENT';
      case EntityType.subscriptionCard:
        return 'SUBSCRIPTION_CARD';
      default:
        return 'UNKNOWN';
    }
  }

  static EntityType fromString(String value) {
    switch (value) {
      case 'REEL':
        return EntityType.reel;
      case 'SHOW':
        return EntityType.show;
      case 'DASHCASH':
        return EntityType.dashcash;
      case 'PRODUCT':
        return EntityType.product;
      case 'BANNER_CONTENT':
        return EntityType.bannerContent;
      case 'SUBSCRIPTION_CARD':
        return EntityType.subscriptionCard;
      default:
        return EntityType.unknown;
    }
  }
}
