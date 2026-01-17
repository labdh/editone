import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ProfileState with ChangeNotifier {
  User? user = null;
  bool isLoggedIn = false;
  PackageInfo? packageInfo = null;

  bool isLoading = false;

  ProfileState() {
    load();

    FirebaseAuth.instance.userChanges().listen(
      (User? user) {
        if (user != null) {
          load();
        }
      },
    );
  }

  void load() async {
    isLoading = true;
    notifyListeners();
    user = await FirebaseAuth.instance.currentUser;
    isLoggedIn = (user?.isAnonymous ?? true) == false;
    packageInfo = await PackageInfo.fromPlatform();
    isLoading = false;
    notifyListeners();
  }
}
