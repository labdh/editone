import 'package:core/enums/layout_sub_section_category.dart';
import 'package:core/enums/widget_type.dart';
import 'package:core/models/banner_content.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/show.dart';
import 'package:equatable/equatable.dart';

class LayoutSubSection extends Equatable {
  final String id;
  final String title;
  final LayoutSubSectionCategory category;
  final EntityType entityType;
  final WidgetType widgetType;
  final List<String> entityIds;
  final String classifiers;
  final LayoutSubsectionName name;

  const LayoutSubSection({
    required this.id,
    required this.title,
    required this.category,
    required this.entityType,
    required this.widgetType,
    required this.entityIds,
    required this.classifiers,
    required this.name,
  });

  factory LayoutSubSection.fromJson(dynamic json) {
    return LayoutSubSection(
      id: json['id'] as String,
      title: json['title'] as String,
      category: LayoutSubSectionCategory.fromString(json['category'] as String),
      entityType: EntityType.fromString(json['entityType'] as String),
      widgetType: WidgetType.fromString(json['widgetType'] as String),
      entityIds: (json['entityIds'] as List<dynamic>).map((e) => e.toString()).toList(),
      classifiers: json['classifiers'] as String,
      name: LayoutSubsectionName(json['name'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'entityType': entityType.name,
      'widgetType': widgetType.name,
      'entityIds': entityIds,
      'classifiers': classifiers,
      'name': name.name,
    };
  }

  @override
  List<Object> get props => [id, title, category, entityType, widgetType, classifiers, name, entityIds];
}

class Layout extends Equatable {
  final List<LayoutSubSection> layoutSubSections;
  final List<BannerContent> bannerContent;
  final List<Show> shows;

  const Layout({
    required this.layoutSubSections,
    required this.bannerContent,
    required this.shows,
  });

  factory Layout.fromJson(dynamic json) {
    return Layout(
      layoutSubSections: (json['layoutSubSections'] as List<dynamic>).map((e) => LayoutSubSection.fromJson(e)).toList(),
      bannerContent: (json['bannerContent'] as List<dynamic>?)?.map((e) => BannerContent.fromJson(e)).toList() ?? [],
      shows: (json['shows'] as List<dynamic>?)?.map((e) => Show.fromJson(e)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'layoutSubSections': layoutSubSections.map((e) => e.toJson()).toList(),
      'bannerContent': bannerContent.map((e) => e.toJson()).toList(),
      'shows': shows.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [layoutSubSections, bannerContent, shows];
}

class LayoutSubsectionName extends BaseEnum {
  static const banner = LayoutSubsectionName('BANNER');
  static const newReleases = LayoutSubsectionName('NEW_RELEASES');
  static const exploreMore = LayoutSubsectionName('EXPLORE_MORE');
  static const topRunningShows = LayoutSubsectionName('TOP_RUNNING');

  const LayoutSubsectionName(super._rawValue);
}
