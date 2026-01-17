import 'package:component_library/constants/spacing_style.dart';
import 'package:core/models/show_user_history.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/ui/screens/my-shows/components/my_show_list_item.dart';

import '../bloc/user_history_bloc.dart';

class MyShowList extends StatelessWidget {
  final List<ShowUserHistory> userShowHistory;

  const MyShowList({super.key, required this.userShowHistory});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<UserHistoryBloc>().add(UserHistoryLoad());
      },
      child: Builder(builder: (context) {
        if (userShowHistory.isEmpty) {
          return Center(
            child: Image.asset('assets/images/my_shows_empty_state.png'),
          );
        }
        return ListView.builder(
          itemCount: userShowHistory.length,
          padding: const EdgeInsets.only(bottom: AppSpacing.m),
          itemBuilder: (BuildContext context, int index) {
            return MyShowListItem(
              showUserHistory: userShowHistory[index],
            );
          },
        );
      }),
    );
  }
}
