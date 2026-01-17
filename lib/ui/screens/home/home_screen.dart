import 'package:component_library/component_library.dart';
import 'package:core/models/base_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/ui/base/base_page.dart';
import 'package:reels/ui/screens/home/components/home_body.dart';

import '../../../bloc/deeplink_bloc/deeplink_cubit.dart';
import 'bloc/home_bloc.dart';

class HomeScreen extends BasePage {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> with BasicPage {
  @override
  Widget pageBody() {
    return BlocListener<DeeplinkCubit, DeeplinkState>(
      listener: (_, state) {
        if (state.currentLink != null) {
          context.push(state.currentLink!.path);
          context.read<DeeplinkCubit>().remove();
        }
      },
      child: BlocBuilder<HomeBloc, HomeBlocState>(
        builder: (context, state) {
          if (state is HomeBlocLoaded) {
            screenLoaded();
          }

          return Scaffold(
            backgroundColor: AppColor.black1,
            body: HomeBody(),
            extendBodyBehindAppBar: true,
            extendBody: true,
          );
        },
      ),
    );
  }

  @override
  BaseEnum screenName() {
    return Position.homeScreen;
  }
}
