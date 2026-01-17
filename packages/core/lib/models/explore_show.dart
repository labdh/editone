import 'package:equatable/equatable.dart';

class ExploreShow extends Equatable {
  final String showId;
  final String reelId;
  final String showName;
  final String description;
  final String thumbnailUrl;
  final String reelUrl;
  final String? subtitleUrl;
  final int sequence;
  final String? nextReelId;
  final int likes;
  final int bookmarks;

  ExploreShow({
    required this.showId,
    required this.reelId,
    required this.showName,
    required this.thumbnailUrl,
    required this.reelUrl,
    required this.subtitleUrl,
    required this.description,
    required this.sequence,
    required this.likes,
    required this.bookmarks,
    this.nextReelId,
  });

  ExploreShow.fromJson(dynamic json)
      : showId = json['showId'].toString(),
        reelId = json['reelId'].toString(),
        showName = json['showName'].toString(),
        thumbnailUrl = json['thumbnailUrl'].toString(),
        reelUrl = json['reelUrl'].toString(),
        sequence = json['sequence'] as int,
        nextReelId = json['nextReelId']?.toString(),
        subtitleUrl = json['subtitleUrl']?.toString(),
        description = json['description'].toString(),
        likes = json['likes'] as int,
        bookmarks = json['bookmarks'] as int;

  ExploreShow copyWith({
    String? showId,
    String? reelId,
    String? showName,
    int? sequence,
    String? thumbnailUrl,
    String? nextReelId,
    String? reelUrl,
    String? subtitleUrl,
    String? description,
    int? likes,
    int? bookmarks,
  }) {
    return ExploreShow(
      showId: showId ?? this.showId,
      reelId: reelId ?? this.reelId,
      showName: showName ?? this.showName,
      sequence: sequence ?? this.sequence,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      reelUrl: reelUrl ?? this.reelUrl,
      nextReelId: nextReelId ?? this.nextReelId,
      subtitleUrl: subtitleUrl ?? this.subtitleUrl,
      description: description ?? this.description,
      likes: likes ?? this.likes,
      bookmarks: bookmarks ?? this.bookmarks,
    );
  }

  @override
  List<Object?> get props => [
        showId,
        reelId,
        showName,
        thumbnailUrl,
        reelUrl,
        subtitleUrl,
      ];

  @override
  String toString() {
    return 'ExploreShow{showName: $showName, sequence: $sequence}';
  }

  Map<String, dynamic> toJson() {
    return {
      'showId': showId,
      'reelId': reelId,
      'showName': showName,
      'thumbnailUrl': thumbnailUrl,
      'reelUrl': reelUrl,
      'subtitleUrl': subtitleUrl,
      'sequence': sequence,
      'nextReelId': nextReelId,
      'likes': likes,
      'bookmarks': bookmarks,
      'description': description,
    };
  }
}
