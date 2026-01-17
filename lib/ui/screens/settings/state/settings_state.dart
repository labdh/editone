import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsState with ChangeNotifier {
  SettingsState() {
    load();

    FirebaseAuth.instance.userChanges().listen(
      (User? user) {
        if (user != null) {
          load();
        }
      },
    );
  }

  PackageInfo? packageInfo = null;

  bool isLoading = false;
  bool isLoggedIn = false;

  void load() async {
    if (!hasListeners) return;
    isLoading = true;
    notifyListeners();
    final user = await FirebaseAuth.instance.currentUser;
    isLoggedIn = (user?.isAnonymous ?? true) == false;
    packageInfo = await PackageInfo.fromPlatform();
    isLoading = false;
    notifyListeners();
  }
}
