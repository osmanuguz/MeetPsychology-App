import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferencesService {
  static const _kPinKey = 'mp_privacy_pin';
  static const _kOnboardingKey = 'mp_onboarding_done';
  static const _kReminderKey = 'mp_daily_reminder';
  static const _kFavExpertsKey = 'mp_fav_experts';
  static const _kLangKey = 'mp_language';
  static const _kSafetyPlanKey = 'mp_safety_plan';
  static const _kGratitudeKey = 'mp_gratitude_logs';

  static final ValueNotifier<String> lang = ValueNotifier<String>('tr');

  static Future<void> loadLanguage() async {
    final p = await SharedPreferences.getInstance();
    lang.value = p.getString(_kLangKey) ?? 'tr';
  }

  static Future<void> setLanguage(String code) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kLangKey, code);
    lang.value = code;
  }

  static Future<String?> getPin() async {
    final p = await SharedPreferences.getInstance();
    final pin = p.getString(_kPinKey);
    return (pin != null && pin.length == 4) ? pin : null;
  }

  static Future<void> setPin(String? pin) async {
    final p = await SharedPreferences.getInstance();
    if (pin == null || pin.isEmpty) {
      await p.remove(_kPinKey);
    } else {
      await p.setString(_kPinKey, pin);
    }
  }

  static Future<bool> isOnboardingDone() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kOnboardingKey) ?? false;
  }

  static Future<void> markOnboardingDone() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kOnboardingKey, true);
  }

  static Future<bool> isReminderEnabled() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_kReminderKey) ?? true;
  }

  static Future<void> setReminderEnabled(bool enabled) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kReminderKey, enabled);
  }

  static Future<Set<String>> getFavoriteExperts() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList(_kFavExpertsKey) ?? []).toSet();
  }

  static Future<Set<String>> toggleFavoriteExpert(String uid) async {
    final p = await SharedPreferences.getInstance();
    final set = (p.getStringList(_kFavExpertsKey) ?? []).toSet();
    if (set.contains(uid)) {
      set.remove(uid);
    } else {
      set.add(uid);
    }
    await p.setStringList(_kFavExpertsKey, set.toList());
    return set;
  }

  static Future<Map<String, String>> getSafetyPlan() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kSafetyPlanKey);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveSafetyPlan(Map<String, String> plan) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kSafetyPlanKey, jsonEncode(plan));
  }

  static Future<List<Map<String, String>>> getGratitudeLogs() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_kGratitudeKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Map<String, String>.from((e as Map).map((k, v) => MapEntry(k.toString(), v.toString()))))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> addGratitudeLog(String date, String text) async {
    final list = await getGratitudeLogs();
    list.insert(0, {'date': date, 'text': text.trim()});
    final trimmed = list.take(30).toList();
    final p = await SharedPreferences.getInstance();
    await p.setString(_kGratitudeKey, jsonEncode(trimmed));
  }
}
