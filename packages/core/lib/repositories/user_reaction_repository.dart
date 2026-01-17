import 'package:core/models/user_reaction.dart';
import 'package:core/requests/user_reaction_requests.dart';

class UserReactionRepository {
  Future<void> insert(UserReactionDTO userReaction) async => await insertUserReactionReq(userReaction);

  Future<void> delete(UserReactionDTO userReaction) async => await deleteUserReactionReq(userReaction);

  Future<UserReactionDTO?> fetch(UserReactionDTO userReaction) async => await fetchUserReactionReq(userReaction);

  Future<List<UserReactionDTO>> fetchAll() async => await fetchUserReactionsReq();
}
