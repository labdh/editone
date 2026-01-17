import 'package:flutter/foundation.dart';

//Use only for stuff not in video player controller
class ControllerState with ChangeNotifier {
  bool ccEnabled;

  ControllerState({
    required this.ccEnabled,
  });

  void updateState({
    bool? ccEnabled,
  }) {
    this.ccEnabled = ccEnabled ?? this.ccEnabled;
    notifyListeners();
  }
}
