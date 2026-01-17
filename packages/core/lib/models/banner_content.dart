import 'package:core/enums/banner_content_type.dart';
import 'package:core/models/banner_data.dart';
import 'package:core/models/show.dart';
import 'package:equatable/equatable.dart';

class BannerContent extends Equatable {
  final BannerData data;
  final BannerContentType contentType;
  final Map<String, String> metadata;

  BannerContent({
    required this.data,
    required this.contentType,
    this.metadata = const {},
  });

  factory BannerContent.fromJson(dynamic json) {
    BannerContentType contentType = BannerContentType.fromString(json['contentType'] as String);
    switch (contentType) {
      case BannerContentType.show:
        return BannerContent(
          data: BannerShow.fromJson(json['data']),
          contentType: contentType,
        );
      default:
        throw Exception('Invalid BannerEntityType');
    }
  }

  Map<String, dynamic> toJson() {
    switch (contentType) {
      case BannerContentType.show:
        return {
          'contentType': contentType.name,
          'data': (data as BannerShow).toJson(),
        };
      default:
        throw Exception('Invalid BannerEntityType');
    }
  }

  @override
  List<Object?> get props => [data.id, contentType, metadata];
}

class BannerShow extends Show implements BannerData {
  BannerShow.fromJson(dynamic json) : super.fromJson(json);

  @override
  Map<String, dynamic> toJson() {
    return super.toJson();
  }

  @override
  String get id => super.id;
}
