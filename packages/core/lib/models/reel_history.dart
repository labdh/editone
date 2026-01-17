import 'dart:convert';

import 'package:equatable/equatable.dart';

class ReelHistory extends Equatable {
  final double duration;
  final double progress;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReelHistory({
    required this.duration,
    required this.progress,
    required this.createdAt,
    required this.updatedAt,
  });

  static ReelHistory fromString(String history) {
    final json = jsonDecode(history) as Map<String, dynamic>;
    return ReelHistory.fromJson(json);
  }

  ReelHistory.fromJson(Map<String, dynamic> json)
      : duration = json['duration'] as double,
        progress = json['progress'] as double,
        createdAt = DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
        updatedAt = DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int);

  Map<String, dynamic> toJson() => {
        'duration': duration,
        'progress': progress,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };

  String toString() {
    return jsonEncode(toJson());
  }

  @override
  List<Object?> get props => [duration, progress, createdAt, updatedAt];
}

class ReelHistoryDTO {
  final String userId;
  final String reelId;
  final String showId;
  final ReelHistory metadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReelHistoryDTO({
    required this.userId,
    required this.reelId,
    required this.showId,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'reelId': reelId,
        'showId': showId,
        'metadata': metadata.toString(),
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      };
}
