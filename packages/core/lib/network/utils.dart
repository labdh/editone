import 'dart:async';

import 'package:core/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:retry/retry.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<String?> getUserCountry() async {
  try {
    const path = 'https://dashtoon.ai/cdn-cgi/trace';
    final response =
        (await retry(maxAttempts: 3, maxDelay: const Duration(seconds: 1), () => Dio().get(path))).data.toString();

    final lines = response.split('\n');
    for (final line in lines) {
      if (line.startsWith('loc=')) {
        return line.split('=')[1];
      }
    }

    return null;
  } catch (e) {
    logger.e('Unable to get country code', error: e);
    return null;
  }
}

Future<String> getCountryISOCode() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey('countryCode')) {
      return prefs.getString('countryCode') ?? 'US';
    }

    final countryCode = await getUserCountry();
    if (countryCode != null) {
      unawaited(prefs.setString('countryCode', countryCode));
      return countryCode;
    } else {
      throw Exception('Country code is null');
    }
  } catch (e) {
    return WidgetsBinding.instance.platformDispatcher.locales.first.countryCode ?? 'US';
  }
}

String sanitizeHeader(String s) {
  return s.replaceAll(RegExp(r"[^a-zA-Z0-9()\-.'\s:,]"), '');
}
