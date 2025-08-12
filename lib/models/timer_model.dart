import 'package:shared_preferences/shared_preferences.dart';

class TimerModel {
  static const _timerKey = 'timer_key';

  static Future<void> saveTimer(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_timerKey, seconds);
  }

  static Future<int> getTimer() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_timerKey) ?? 15;
  }

  static Future<void> clearTimer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_timerKey);
  }
}
