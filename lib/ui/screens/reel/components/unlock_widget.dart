import 'package:analytics/analytics.dart';
import 'package:component_library/component_library.dart';
import 'package:core/models/reel.dart';
import 'package:core/models/show.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:reels/bloc/ads_cubit/ads_cubit.dart';
import 'package:reels/bloc/wallet_bloc/wallet_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/reels/reels_bloc.dart';
import 'package:reels/ui/screens/reel/bloc/show/show_bloc.dart';
import 'package:reels/ui/screens/wallet/wallet_bottom_sheet.dart';

class UnlockWidget extends StatelessWidget {
  final Reel reel;

  const UnlockWidget({
    super.key,
    required this.reel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReelsBloc, ReelsState>(
      builder: (context, reelState) {
        return BlocBuilder<WalletBloc, WalletState>(
          builder: (context, walletState) {
            return BlocBuilder<ShowBloc, ShowState>(
              builder: (context, showState) {
                if (reelState is! ReelsLoadedState ||
                    showState is! ShowLoadedState ||
                    walletState is! WalletLoadedState) return Container();

                return ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppBorder.m),
                    topRight: Radius.circular(AppBorder.m),
                  ),
                  child: DashBottomSheet(
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.m,
                          right: AppSpacing.m,
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Unlock Episode",
                                style: AppText.heading2,
                              ),
                            ),
                            SizedBox(
                              height: AppSpacing.l,
                            ),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "Episode Cost",
                                      style: AppText.body1,
                                    ),
                                    Spacer(),
                                    Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/coin.png",
                                          width: 24,
                                          height: 24,
                                        ),
                                        SizedBox(
                                          width: AppSpacing.xxs,
                                        ),
                                        Text(
                                          '${reel.lockData.price}',
                                          style: AppText.heading3,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Divider(
                                  color: AppColor.baseGray.withOpacity(0.5),
                                  thickness: 2,
                                )
                              ],
                            ),
                            Column(
                              children: [
                                SizedBox(
                                  height: AppSpacing.m,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      "Wallet Balance",
                                      style: AppText.body1,
                                    ),
                                    Spacer(),
                                    Row(
                                      children: [
                                        Image.asset(
                                          "assets/images/coin.png",
                                          width: 24,
                                          height: 24,
                                        ),
                                        SizedBox(
                                          width: AppSpacing.xxs,
                                        ),
                                        Text(
                                          '${walletState.balance}',
                                          style: AppText.heading3,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Divider(
                                  color: AppColor.baseGray.withOpacity(0.5),
                                  thickness: 2,
                                )
                              ],
                            ),
                            SizedBox(
                              height: AppSpacing.m,
                            ),
                            ReelUnlockWidget(
                              show: showState.show,
                              reel: reel,
                            ),
                            SizedBox(
                              height: AppSpacing.m,
                            ),
                            CoinUnlockWidget(
                              reel: reel,
                              show: showState.show,
                            ),
                            SizedBox(
                              height: AppSpacing.m,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class ReelUnlockWidget extends StatelessWidget {
  final Reel reel;
  final Show show;

  const ReelUnlockWidget({
    super.key,
    required this.reel,
    required this.show,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdsCubit, AdsState>(
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: DashButton(
            useTinted: true,
            prefix: Icon(
              Icons.play_arrow,
              color: AppColor.primary,
            ),
            label: 'Watch an Ad to unlock for free',
            textStyle: AppText.heading3.copyWith(
              color: AppColor.primary,
            ),
            onPressed: () {
              context.read<AdsCubit>().showAd(
                    sequence: reel.sequence,
                    entityId: reel.id,
                    startSequence: -1,
                  );
              context.read<ReelsBloc>().add(ReelUnlockEvent(reelId: reel.id));
            },
            name: AnalyticsEvent.unlock,
          ),
        );
      },
    );
  }
}

class CoinUnlockWidget extends StatelessWidget {
  final Reel reel;
  final Show show;

  const CoinUnlockWidget({
    super.key,
    required this.reel,
    required this.show,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, state) {
        if (state is! WalletLoadedState) return Container();

        final balanceSufficient = state.balance >= reel.lockData.price;

        return SizedBox(
          width: double.infinity,
          height: 52,
          child: DashButton(
            useTinted: false,
            prefix: SvgPicture.asset(
              "assets/svg/lock-open-outline.svg",
              width: 16,
              height: 16,
            ),
            label: balanceSufficient ? 'Unlock this episode' : 'Buy coins to unlock',
            textStyle: AppText.heading3,
            onPressed: () {
              if (balanceSufficient)
                context.read<ReelsBloc>().add(ReelUnlockEvent(reelId: reel.id));
              else {
                showWalletBottomSheet(context);
              }
            },
            name: AnalyticsEvent.unlock,
          ),
        );
      },
    );
  }
}
