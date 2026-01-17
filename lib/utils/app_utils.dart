import 'dart:async';

import 'package:flutter/cupertino.dart';

Future<void> onAppResume({
  Duration timeout = const Duration(seconds: 30),
}) async {
  Completer<void> completer = Completer();

  final lifecycle = AppLifecycleListener(
    onResume: () {
      if (!completer.isCompleted) {
        completer.complete();
      }
    },
  );

  await completer.future.timeout(timeout);
  lifecycle.dispose();
}
