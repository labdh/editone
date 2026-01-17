import 'package:core/models/base_enum.dart';

class Position extends BaseEnum {
  const Position(super._rawValue);

  static const walletBottomSheet = Position('WALLET_BOTTOM_SHEET');
  static const walletScreen = Position('WALLET_SCREEN');
  static const profileScreen = Position('PROFILE_SCREEN');
  static const reelScreen = Position('REELS_SCREEN');
  static const settingsScreen = Position('SETTINGS_SCREEN');
  static const deleteProfileScreen = Position('DELETE_PROFILE_SCREEN');
  static const showEndCrosswalk = Position('SHOW_END_CROSSWALK');
  static const transactionHistoryScreen = Position('TRANSACTION_HISTORY_SCREEN');
  static const homeScreen = Position('HOME_SCREEN');
  static const exploreScreen = Position('EXPLORE_SCREEN');
  static const showListScreen = Position('SHOW_LIST_SCREEN');
  static const myShowsScreen = Position('MY_SHOWS_SCREEN');
  static const unknown = Position('UNKNOWN');

  static const values = [
    homeScreen,
    showListScreen,
    exploreScreen,
    walletBottomSheet,
    walletScreen,
    profileScreen,
    reelScreen,
    settingsScreen,
    transactionHistoryScreen,
    showEndCrosswalk,
    myShowsScreen,
    unknown,
  ];

  static Position valueOf(String rawValue) {
    return values.firstWhere((e) => e.name == rawValue, orElse: () => unknown);
  }
}
