import 'package:core/core.dart';
import 'package:core/models/reel_history.dart';
import 'package:equatable/equatable.dart';

class Reel extends Equatable {
  final String id;
  final String reelId;
  final String name;
  final int sequence;
  final int season;
  final String thumbnailUrl;
  final String videoUrl;
  final String subtitleUrl;
  final LockData lockData;
  final ReelHistory? history;
  final ReelStatus state;
  final DateTime releasedAt;
  final int likes;

  Reel({
    required this.id,
    required this.reelId,
    required this.name,
    required this.sequence,
    required this.season,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.subtitleUrl,
    required this.lockData,
    required this.releasedAt,
    required this.state,
    required this.likes,
    this.history,
  });

  Reel.fromJson(Map<String, dynamic> json)
      : id = json['id'].toString(),
        reelId = json['reelId'].toString(),
        name = json['name'].toString(),
        sequence = json['sequence'] as int,
        season = json['season'] != null ? json['season'] as int : 1,
        thumbnailUrl = json['thumbnailUrl'].toString(),
        videoUrl = json['videoUrl'].toString(),
        subtitleUrl = json['subtitleUrl'].toString(),
        lockData = LockData.fromJson(json['lockData'] as Map<String, dynamic>),
        state = ReelStatus.fromString(json['state'].toString()),
        releasedAt = DateTime.fromMillisecondsSinceEpoch(json['releasedAt'] as int),
        history = json['history'] == null ? null : ReelHistory.fromString(json['history'] as String),
        likes = json['likes'] as int;

  Reel copyWith({
    String? id,
    String? reelId,
    String? name,
    int? sequence,
    int? season,
    String? thumbnailUrl,
    String? videoUrl,
    String? subtitleUrl,
    LockData? lockData,
    ReelHistory? history,
    ReelStatus? state,
    DateTime? releasedAt,
    int? likes,
  }) {
    return Reel(
      id: id ?? this.id,
      reelId: reelId ?? this.reelId,
      name: name ?? this.name,
      sequence: sequence ?? this.sequence,
      season: season ?? this.season,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      subtitleUrl: subtitleUrl ?? this.subtitleUrl,
      lockData: lockData ?? this.lockData,
      history: history ?? this.history,
      state: state ?? this.state,
      releasedAt: releasedAt ?? this.releasedAt,
      likes: likes ?? this.likes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        reelId,
        name,
        sequence,
        season,
        thumbnailUrl,
        videoUrl,
        subtitleUrl,
        lockData,
        history,
        state,
        releasedAt,
      ];
}

class LockData extends Equatable {
  final bool locked;
  final int price;

  LockData({
    required this.locked,
    required this.price,
  });

  LockData.fromJson(Map<String, dynamic> json)
      : locked = json['locked'] as bool,
        price = json['price'] as int;

  Map<String, dynamic> toJson() => {
        'locked': locked,
        'price': price,
      };

  LockData copyWith({
    bool? locked,
    int? price,
  }) {
    return LockData(
      locked: locked ?? this.locked,
      price: price ?? this.price,
    );
  }

  @override
  List<Object?> get props => [locked, price];
}

enum ReelStatus {
  published,
  unpublished,
  wip,
  deleted,
  unknown,
  ;

  static ReelStatus fromString(String state) {
    switch (state) {
      case 'PUBLISHED':
        return ReelStatus.published;
      case 'UNPUBLISHED':
        return ReelStatus.unpublished;
      case 'WIP':
        return ReelStatus.wip;
      case 'DELETED':
        return ReelStatus.deleted;
      default:
        logger.e('Unknown reel state: $state');
        return ReelStatus.unknown;
    }
  }
}
