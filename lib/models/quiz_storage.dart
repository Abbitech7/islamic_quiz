import 'package:shared_preferences/shared_preferences.dart';

class QuizStorage {
  static const String lastPlayedKey = 'lastPlayedDate';

  static Future<void> saveLastPlayedDate() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    prefs.setString(lastPlayedKey, today.toIso8601String());
  }

  static Future<bool> hasPlayedToday() async {
    final prefs = await SharedPreferences.getInstance();
    final lastPlayed = prefs.getString(lastPlayedKey);

    if (lastPlayed == null) return false;

    final lastDate = DateTime.parse(lastPlayed);
    final now = DateTime.now();

    return lastDate.year == now.year &&
        lastDate.month == now.month &&
        lastDate.day == now.day;
  }
}
