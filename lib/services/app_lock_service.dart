import 'package:shared_preferences/shared_preferences.dart';

class AppPreferencesService {
  static const _kPinKey = 'mp_privacy_pin';
  static const _kOnboardingKey = 'mp_onboarding_done';
  static const _kReminderKey = 'mp_daily_reminder';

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
}
