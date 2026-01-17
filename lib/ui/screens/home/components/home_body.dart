import 'package:flutter/cupertino.dart';
import 'package:reels/ui/screens/home/components/render_layout.dart';
import 'package:reels/ui/screens/home/components/top_bar.dart';

class HomeBody extends StatefulWidget {
  const HomeBody({super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  final ValueNotifier<bool> topBarVisibility = ValueNotifier(true);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RenderLayout(
          topBarVisibilityNotifier: topBarVisibility,
        ),
        TopBar(visibilityNotifier: topBarVisibility),
      ],
    );
  }
}
