import 'package:component_library/component_library.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/show_user_history.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/ui/base/base_page.dart';
import 'package:reels/ui/screens/my-shows/bloc/user_history_bloc.dart';
import 'package:reels/ui/screens/my-shows/components/my_show_list.dart';

import '../../../models/enums/positions.dart';

class MyShowsScreen extends BasePage {
  const MyShowsScreen({
    super.key,
  });

  @override
  MyShowsScreenState createState() => MyShowsScreenState();
}

class MyShowsScreenState extends BaseState<MyShowsScreen> with BasicPage {
  @override
  BaseEnum screenName() => Position.myShowsScreen;

  @override
  Widget pageBody() {
    return BlocBuilder<UserHistoryBloc, UserHistoryState>(builder: (context, userHistoryState) {
      bool showLoader = true;
      List<ShowUserHistory> userHistory = [];
      if (userHistoryState is UserHistoryLoading) {
        showLoader = userHistoryState.history.isEmpty;
        userHistory = userHistoryState.history;
      } else if (userHistoryState is UserHistoryLoaded) {
        showLoader = false;
        userHistory = userHistoryState.history;
      }

      if (!showLoader) screenLoaded();

      return Scaffold(
        backgroundColor: AppColor.black1,
        appBar: AppBar(
          titleTextStyle: AppText.heading1,
          backgroundColor: AppColor.black1,
          surfaceTintColor: AppColor.black1,
          centerTitle: false,
          title: Text(
            'My Shows',
          ),
        ),
        body: Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
          child: (!showLoader)
              ? MyShowList(
                  userShowHistory: userHistory,
                )
              : Center(
                  child: CircularProgressIndicator(),
                ),
        ),
      );
    });
  }
}
