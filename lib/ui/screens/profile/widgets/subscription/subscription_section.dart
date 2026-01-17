import 'package:component_library/component_library.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reels/bloc/subscription_bloc/subscription_cubit.dart';
import 'package:reels/ui/screens/profile/widgets/profile_divider.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/active_subscription_info.dart';
import 'package:reels/ui/screens/profile/widgets/subscription/subscription_card.dart';
import 'package:reels/utils/subscription_utils.dart';

class SubscriptionSection extends StatefulWidget {
  const SubscriptionSection({super.key});

  @override
  State<SubscriptionSection> createState() => _SubscriptionSectionState();
}

class _SubscriptionSectionState extends State<SubscriptionSection> {
  @override
  void initState() {
    context.read<SubscriptionCubit>().load();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, subscriptionState) {
        if (subscriptionState.products.isEmpty) {
          return Container();
        }

        final isSubscribed = subscriptionState.customerInfo?.isActive ?? false;
        debugPrint("customer: ${subscriptionState.customerInfo}");
        debugPrint("isSubscribed: $isSubscribed");

        return isSubscribed
            ? Column(
                children: [
                  ActiveSubscriptionInfo(),
                  SizedBox(
                    height: AppSpacing.l,
                  ),
                  ProfileDivider(),
                ],
              )
            : SubscriptionCard();
      },
    );
  }
}
