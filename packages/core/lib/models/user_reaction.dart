import 'package:equatable/equatable.dart';

import 'entity.dart';

enum Reaction {
  like,
  bookmark,
  dislike;

  static Reaction fromString(String reaction) {
    switch (reaction) {
      case "LIKE":
        return Reaction.like;
      case "DISLIKE":
        return Reaction.dislike;
      case "BOOKMARK":
        return Reaction.bookmark;
      default:
        throw Exception("Invalid reaction");
    }
  }

  static String fromEnum(Reaction reaction) {
    switch (reaction) {
      case Reaction.like:
        return "LIKE";
      case Reaction.bookmark:
        return "BOOKMARK";
      case Reaction.dislike:
        return "DISLIKE";
    }
  }
}

class UserReactionDTO extends Equatable {
  final EntityType entityType;
  final String entityId;
  final Reaction reaction;

  UserReactionDTO({
    required this.entityType,
    required this.entityId,
    required this.reaction,
  });

  Map<String, dynamic> toJson() {
    return {
      'entityType': entityType.name,
      'entityId': entityId,
      'reaction': reaction.name,
    };
  }

  UserReactionDTO.fromJson(dynamic json)
      : entityType = EntityType.fromString(json["entityType"].toString()),
        entityId = json["entityId"].toString(),
        reaction = Reaction.fromString(json["reaction"].toString());

  @override
  List<Object> get props => [entityType, entityId, reaction];
}
