import 'package:flutter/cupertino.dart';

class CoinArray extends StatelessWidget {
  const CoinArray({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 48,
          child: Image.asset(
            'assets/images/coin.png',
            height: 32,
            width: 32,
          ),
        ),
        Positioned(
          left: 32,
          child: Image.asset(
            'assets/images/coin.png',
            height: 32,
            width: 32,
          ),
        ),
        Positioned(
          left: 16,
          child: Image.asset(
            'assets/images/coin.png',
            height: 32,
            width: 32,
          ),
        ),
        Image.asset(
          'assets/images/coin.png',
          height: 32,
          width: 32,
        ),
        SizedBox(
          width: 32 * 3,
        ),
      ],
    );
  }
}
