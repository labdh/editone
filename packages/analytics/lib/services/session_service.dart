import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SessionService {
  Duration _sessionTimeout = const Duration(milliseconds: 1000 * 60 * 5);
  final Uuid _uuid = const Uuid();
  String _sessionId = '';
  Timer? _timer;

  static final SessionService _instance = SessionService._internal();

  factory SessionService() => _instance;

  SessionService._internal();

  void init({required int timeout}) async {
    try {
      _sessionTimeout = Duration(milliseconds: timeout);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? lastSessionId = prefs.getString('lastSessionId');
      final int lastSessionStartTime = prefs.getInt('lastSessionStartTime') ?? DateTime.now().millisecondsSinceEpoch;

      final sessionDuration = DateTime.now().millisecondsSinceEpoch - lastSessionStartTime;

      if (lastSessionId != null && lastSessionId.isNotEmpty && sessionDuration < _sessionTimeout.inMilliseconds) {
        _sessionId = lastSessionId;
        _startTimer();
      } else {
        _resetSession();
      }
    } catch (e) {
      _resetSession();
    }
  }

  String get sessionId => _sessionId;

  void _resetSession() async {
    _sessionId = _uuid.v1();
    _startTimer();
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('lastSessionId', _sessionId);
    prefs.setInt('lastSessionStartTime', DateTime.now().millisecondsSinceEpoch);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(_sessionTimeout, _resetSession);
  }

  void extend() {
    _startTimer();
  }

  void dispose() {
    _timer?.cancel();
  }
}
