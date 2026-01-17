import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceService {
  final StreamController<SharedPreferenceKey> _changeListeners = StreamController<SharedPreferenceKey>.broadcast();
  late SharedPreferences _prefs;

  static Future<SharedPreferenceService> init() async {
    SharedPreferenceService sp = SharedPreferenceService();
    sp._prefs = await SharedPreferences.getInstance();
    return sp;
  }

  String? get(String key, {String? defaultValue}) {
    return _prefs.getString(key) ?? defaultValue;
  }

  Future<void> set(String key, String value) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: setString: ${key} = $value');
    }
    await _prefs.setString(key, value);
  }

  String? getString(SharedPreferenceKey key, {String? defaultValue}) {
    return _prefs.getString(key.name) ?? defaultValue;
  }

  int? getInt(SharedPreferenceKey key, {int? defaultValue}) {
    return _prefs.getInt(key.name) ?? defaultValue;
  }

  bool getBool(SharedPreferenceKey key, {bool defaultValue = false}) {
    return _prefs.getBool(key.name) ?? defaultValue;
  }

  List<String>? getList(SharedPreferenceKey key, {List<String>? defaultValue}) {
    return _prefs.getStringList(key.name) ?? defaultValue;
  }

  Future<void> setString(SharedPreferenceKey key, String value) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: setString: ${key.name} = $value');
    }

    await _prefs.setString(key.name, value);
    _notifyListeners(key);
  }

  Future<void> setInt(SharedPreferenceKey key, int value) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: setInt: ${key.name} = $value');
    }

    await _prefs.setInt(key.name, value);
    _notifyListeners(key);
  }

  Future<void> setBool(SharedPreferenceKey key, bool value) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: setBool: ${key.name} = $value');
    }

    await _prefs.setBool(key.name, value);
    _notifyListeners(key);
  }

  Future<void> setList(SharedPreferenceKey key, List<String> value) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: setList: ${key.name} = $value');
    }

    await _prefs.setStringList(key.name, value);
    _notifyListeners(key);
  }

  Future<void> appendList(SharedPreferenceKey key, String value, {bool duplicates = true}) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: append: ${key.name} = $value');
    }

    List<String> list = getList(key) ?? [];
    list.add(value);

    await _prefs.setStringList(key.name, duplicates ? list : list.toSet().toList());
    _notifyListeners(key);
  }

  Future<void> removeFromList(SharedPreferenceKey key, String value, {bool duplicates = true}) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: removeFromList: ${key.name} = $value');
    }

    List<String> list = getList(key) ?? [];
    list.remove(value);

    await _prefs.setStringList(key.name, duplicates ? list : list.toSet().toList());
    _notifyListeners(key);
  }

  dynamic getJSON(SharedPreferenceKey key, {dynamic defaultValue}) {
    final String? jsonString = _prefs.getString(key.name);
    if (jsonString == null) {
      return defaultValue;
    }
    return jsonDecode(jsonString);
  }

  Future<void> setJSON(SharedPreferenceKey key, dynamic value) async {
    if (kDebugMode) {
      print('SharedPreferenceService :: setJSON: ${key.name} = $value');
    }
    final String jsonString = jsonEncode(value);
    await _prefs.setString(key.name, jsonString);
    _notifyListeners(key);
  }

  bool containsKey(SharedPreferenceKey key) {
    return _prefs.containsKey(key.name);
  }

  void _notifyListeners(SharedPreferenceKey key) {
    _changeListeners.add(key);
  }

  Future<void> remove(SharedPreferenceKey key) async {
    await _prefs.remove(key.name);
  }

  Future<void> clear() async {
    await _prefs.clear();
  }

  StreamSubscription<SharedPreferenceKey> addListener(void Function(SharedPreferenceKey) listener) {
    return _changeListeners.stream.listen(listener);
  }
}

enum SharedPreferenceKey {
  name,
  referrerUserId,
  referralCode,
  lastSessionId,
  lastSessionStartTime,
  firstTimeLaunch,
  adsEnabled,
  subscriptionAB,
  pendingPayments,
  paymentErrors,
  exploreSwipeToolTipShown,
  countryCode,
  dailyWatchTime,
  dailyWatchEventSent,
  dailyWatchTimeLastUpdated,
  numATTDialogsShown,
  watchedEpisodes,
}
