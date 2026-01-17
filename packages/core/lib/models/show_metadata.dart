import 'package:equatable/equatable.dart';

class ShowMetadata extends Equatable {
  final ShowMetadataType type;
  final String value;

  ShowMetadata({
    required this.type,
    required this.value,
  });

  factory ShowMetadata.fromJson(Map<String, dynamic> json) {
    return ShowMetadata(
      type: ShowMetadataType.fromString(json['type'].toString()),
      value: json['value'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString(),
      'value': value,
    };
  }

  @override
  List<Object?> get props => [type, value];
}

enum ShowMetadataType {
  portraitThumbnail,
  totalViews,
  likesCount,
  bookmarksCount,
  metaTags,
  bannerThumbnail,
  unknown,
  seriesFinaleEpisode,
  thumbnail5X8,
  thumbnail4X5;

  static ShowMetadataType fromString(String type) {
    switch (type) {
      case 'PORTRAIT_THUMBNAIL':
        return ShowMetadataType.portraitThumbnail;
      case 'TOTAL_VIEWS':
        return ShowMetadataType.totalViews;
      case 'LIKES_COUNT':
        return ShowMetadataType.likesCount;
      case 'BOOKMARKS_COUNT':
        return ShowMetadataType.bookmarksCount;
      case 'META_TAGS':
        return ShowMetadataType.metaTags;
      case 'BANNER_THUMBNAIL':
        return ShowMetadataType.bannerThumbnail;
      case 'THUMBNAIL_5X8':
        return ShowMetadataType.thumbnail5X8;
      case 'THUMBNAIL_4X5':
        return ShowMetadataType.thumbnail4X5;
      case 'SERIES_FINALE_EPISODE':
        return ShowMetadataType.seriesFinaleEpisode;
      default:
        return ShowMetadataType.unknown;
    }
  }

  @override
  String toString() {
    switch (this) {
      case ShowMetadataType.portraitThumbnail:
        return 'PORTRAIT_THUMBNAIL';
      case ShowMetadataType.totalViews:
        return 'TOTAL_VIEWS';
      case ShowMetadataType.likesCount:
        return 'LIKES_COUNT';
      case ShowMetadataType.bookmarksCount:
        return 'BOOKMARKS_COUNT';
      case ShowMetadataType.metaTags:
        return 'META_TAGS';
      case ShowMetadataType.bannerThumbnail:
        return 'BANNER_THUMBNAIL';
      case ShowMetadataType.thumbnail5X8:
        return 'THUMBNAIL_5X8';
      case ShowMetadataType.thumbnail4X5:
        return 'THUMBNAIL_4X5';
      case ShowMetadataType.seriesFinaleEpisode:
        return 'SERIES_FINALE_EPISODE';
      default:
        return 'UNKNOWN';
    }
  }
}
