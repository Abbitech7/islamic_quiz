import 'dart:convert';

import 'package:islamic_quiz/models/question_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BookmarkModel {
  static const _bookmarkKey = 'quiz_bookmark';
  static const _scoreKey = 'save_score';

  static const String keyAttemptedQue = 'attempted';
  static const String keyQuestionIndex = 'questionIndex';
  static const String keyScore = 'score';

  static Future<void> saveBookmark({
   required Question question,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> bookmarksJson = prefs.getStringList(_bookmarkKey) ?? [];
    final bookmarks = bookmarksJson
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
    bookmarks.removeWhere((b) => b['id'] == question.id);
    bookmarks.add(question.toJson());

    await prefs.setStringList(
      _bookmarkKey,
      bookmarks.map((b) => jsonEncode(b)).toList(),
    );
  }

  static Future<List<Question>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarksJson = prefs.getStringList(_bookmarkKey) ?? [];
    return bookmarksJson
        .map((e) => Question.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  static Future<bool> isBookmarked(int questionId) async {
    final bookmarks = await getBookmarks();
    return bookmarks.any((q) => q.id == questionId);
  }

  static Future<void> removeBookmark(int questionId) async {
    final prefs = await SharedPreferences.getInstance();
    final bookmarks = await getBookmarks();
    bookmarks.removeWhere((q) => q.id == questionId);
    await prefs.setStringList(
      _bookmarkKey,
      bookmarks.map((q) => jsonEncode(q.toJson())).toList(),
    );
  }

  static Future<void> clearBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_bookmarkKey);
  }

  static Future<void> saveScore({
    required int attemptedQue,
    required int score,
    required int questionIndex,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final scoreData = {
      keyAttemptedQue: attemptedQue,
      keyScore: score,
      keyQuestionIndex: questionIndex,
    };
    await prefs.setString(_scoreKey, jsonEncode(scoreData));
  }

  static Future<Map<String, dynamic>?> getScore() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_scoreKey);
    if (data == null) return null;
    return jsonDecode(data);
  }

  static Future<void> clearScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scoreKey);
  }
}
