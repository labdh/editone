import 'package:core/constants/endpoints.dart';
import 'package:core/models/entity.dart';
import 'package:core/models/user_reaction.dart';
import 'package:core/network/http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<void> insertUserReactionReq(UserReactionDTO userReaction) async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userReactionPrefix';
  await httpClient.post(path, userReaction, maxAttempts: 3);
}

Future<void> deleteUserReactionReq(UserReactionDTO userReaction) async {
  const path =
      '$reelApiPrefix$apiPrefix$v1Prefix$userReactionPrefix/entityType/{entityType}/entityId/{entityId}/reactionType/{reaction}';
  await httpClient.delete(path, {},
      parameters: {
        'entityType': userReaction.entityType.name,
        'entityId': userReaction.entityId,
        'reaction': userReaction.reaction.name,
      },
      maxAttempts: 3);
}

Future<UserReactionDTO?> fetchUserReactionReq(UserReactionDTO userUpdateNameRequest) async {
  const path =
      '$reelApiPrefix$apiPrefix$v1Prefix$userReactionPrefix/entityType/{entityType}/entityId/{entityId}/reactionType/{reaction}';
  final response = await httpClient.get(path,
      parameters: {
        'entityType': userUpdateNameRequest.entityType,
        'entityId': userUpdateNameRequest.entityId,
        'reactionType': userUpdateNameRequest.reaction,
      },
      maxAttempts: 3);
  return response == null ? null : compute(UserReactionDTO.fromJson, response);
}

Future<List<UserReactionDTO>> fetchUserReactionsReq() async {
  const path = '$reelApiPrefix$apiPrefix$v1Prefix$userReactionPrefix/reactions';
  final List<dynamic>? response =
      await httpClient.post<List<dynamic>>(path, [EntityType.show.name, EntityType.reel.name], maxAttempts: 3);
  return compute(
    (response) =>
        response
            ?.map((element) => UserReactionDTO.fromJson(element))
            .toList() ??
        [],
    response,
  );
}
