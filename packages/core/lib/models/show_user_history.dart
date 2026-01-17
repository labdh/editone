import 'package:core/models/show.dart';
import 'package:equatable/equatable.dart';

class ShowUserHistory extends Equatable {
  final Show show;
  final int maxWatchedReelSequence;
  final int totalReels;
  final DateTime updatedAt;

  ShowUserHistory({
    required this.show,
    required this.maxWatchedReelSequence,
    required this.totalReels,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [show, maxWatchedReelSequence, totalReels, updatedAt];

  ShowUserHistory copyWith({
    Show? show,
    int? maxWatchedReelSequence,
    int? totalReels,
    DateTime? updatedAt,
  }) {
    return ShowUserHistory(
      show: show ?? this.show,
      maxWatchedReelSequence: maxWatchedReelSequence ?? this.maxWatchedReelSequence,
      totalReels: totalReels ?? this.totalReels,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ShowUserHistory.fromJson(dynamic json) {
    return ShowUserHistory(
      show: Show.fromJson(json['show'] as Map<String, dynamic>),
      maxWatchedReelSequence: json['maxWatchedReelSequence'] as int,
      totalReels: json['totalReels'] as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int),
    );
  }
}
