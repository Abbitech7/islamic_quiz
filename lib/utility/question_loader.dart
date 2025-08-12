import "dart:convert";
import "package:flutter/services.dart";
import "package:islamic_quiz/models/question_model.dart";

Future<List<Question>> loadQuestions() async {
  final raw = await rootBundle.loadString('assets/data/questions.json');
  final List decoded = jsonDecode(raw);
  return decoded.map((e) => Question.fromJson(e)).toList();
}
