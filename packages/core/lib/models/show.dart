import 'package:core/core.dart';
import 'package:core/models/show_metadata.dart';
import 'package:equatable/equatable.dart';

class Show extends Equatable {
  final String id;
  final String name;
  final String description;
  final String thumbnailUrl;
  final double rating;
  final String createdBy;
  final DateTime releasedAt;
  final List<String> genres;
  final List<String> tropes;
  final List<String> tags;
  final List<String> creators;
  final String publisher;
  final ShowStatus state;
  final List<ShowMetadata> metadata;
  final int likes;
  final int bookmarks;

  Show({
    required this.id,
    required this.name,
    required this.description,
    required this.thumbnailUrl,
    required this.rating,
    required this.createdBy,
    required this.releasedAt,
    required this.genres,
    required this.tropes,
    required this.tags,
    required this.state,
    required this.metadata,
    required this.creators,
    required this.publisher,
    required this.likes,
    required this.bookmarks,
  });

  Show.fromJson(dynamic json)
      : id = json['id'].toString(),
        name = json['name'].toString(),
        description = json['description'].toString(),
        thumbnailUrl = json['thumbnailUrl'].toString(),
        rating = json['rating'] as double? ?? 0.0,
        createdBy = json['createdBy'].toString(),
        releasedAt = DateTime.fromMillisecondsSinceEpoch(json['releasedAt'] as int? ?? 0),
        genres = (json['genres'] as List? ?? []).map((e) => e.toString()).toList(),
        tropes = (json['tropes'] as List? ?? []).map((e) => e.toString()).toList(),
        tags = (json['tags'] as List? ?? []).map((e) => e.toString()).toList(),
        state = ShowStatus.fromString(json['state'].toString()),
        metadata =
            (json['metadata'] as List? ?? []).map((e) => ShowMetadata.fromJson(e as Map<String, dynamic>)).toList(),
        creators = (json['creators'] as List? ?? []).map((e) => e.toString()).toList(),
        publisher = json['publisher'].toString(),
        likes = json['likes'] as int? ?? 0,
        bookmarks = json['bookmarks'] as int? ?? 0;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': name,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'rating': rating,
      'createdBy': createdBy,
      'releasedAt': releasedAt.millisecondsSinceEpoch,
      'genres': genres,
      'tropes': tropes,
      'tags': tags,
      'state': state.toString(),
      'metadata': metadata.map((e) => e.toJson()).toList(),
      'creators': creators,
      'publisher': publisher,
      'likes': likes,
      'bookmarks': bookmarks,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        thumbnailUrl,
        rating,
        createdBy,
        releasedAt,
        genres,
        tropes,
        tags,
        state,
        metadata,
        creators,
        publisher,
      ];

  @override
  String toString() {
    return 'Show {name: $name}';
  }
}

enum ShowStatus {
  published,
  wip,
  unpublished,
  unknown,
  ;

  @override
  String toString() {
    switch (this) {
      case ShowStatus.published:
        return 'PUBLISHED';
      case ShowStatus.wip:
        return 'WIP';
      case ShowStatus.unpublished:
        return 'UNPUBLISHED';
      default:
        return 'UNKNOWN';
    }
  }

  static ShowStatus fromString(String value) {
    switch (value) {
      case 'PUBLISHED':
        return ShowStatus.published;
      case 'WIP':
        return ShowStatus.wip;
      case 'UNPUBLISHED':
        return ShowStatus.unpublished;
      default:
        logger.w('Unknown show status: $value');
        return ShowStatus.unknown;
    }
  }
}
