import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/models/question_model.dart';
import 'package:flutter/material.dart';
import 'package:islamic_quiz/provider/timer_provider.dart';

class QuizState {
  final List<Question> questions;
  final int currentIndex;
  final int score;
  final int attemptedQuestion;
  final Color color;
  final int? correctAnswerIndex;

  const QuizState({
    required this.questions,
    required this.currentIndex,
    required this.score,
    required this.attemptedQuestion,
    required this.color,
    this.correctAnswerIndex,
  });

  QuizState copyWith({
    List<Question>? questions,
    int? currentIndex,
    int? score,
    int? attemptedQuestion,
    Color? color,
    int? correctAnswerIndex,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      score: score ?? this.score,
      attemptedQuestion: attemptedQuestion ?? this.attemptedQuestion,
      color: color ?? this.color,
      correctAnswerIndex: correctAnswerIndex ?? this.correctAnswerIndex,
    );
  }
}

class QuizController extends StateNotifier<QuizState> {
  QuizController()
    : super(
        QuizState(
          questions: [],
          currentIndex: 0,
          score: 0,
          attemptedQuestion: 0,
          color: primaryColor,
          correctAnswerIndex: null,
        ),
      );

  Future<void> loadQuestions(
    List<Question> questions,
    int currenstIndx,
    int scr,
    int attemptedQesn,
    WidgetRef ref,
  ) async {
    state = QuizState(
      questions: questions,
      currentIndex: currenstIndx,
      score: scr,
      attemptedQuestion: attemptedQesn,
      color: primaryColor,
      correctAnswerIndex: null,
    );
    if (questions.isNotEmpty) {
      ref.read(timerProvider.notifier).start();
    }
  }

  void answer(int selectedIndex) {
    if (state.currentIndex >= state.questions.length) return;

    final correctIndex = state.questions[state.currentIndex].answerIndex;

    final isCorrect = correctIndex == selectedIndex;
    final updatedScore = isCorrect ? state.score + 1 : state.score;
    final newColor = isCorrect ? Colors.green.shade300 : Colors.red.shade300;

    state = state.copyWith(
      score: updatedScore,
      color: newColor,
      attemptedQuestion: state.attemptedQuestion + 1,
      correctAnswerIndex: correctIndex,
    );
  }

  Future<void> next(WidgetRef ref) async {
    if (state.currentIndex + 1 >= state.questions.length) return;

    state = state.copyWith(
      currentIndex: state.currentIndex + 1,
      color: primaryColor,
      correctAnswerIndex: null,
    );

    ref.read(timerProvider.notifier).start();
  }

  Future<void> prev(WidgetRef ref) async {
    if (state.currentIndex <= 0) return;

    state = state.copyWith(
      currentIndex: state.currentIndex - 1,
      color: primaryColor,
      correctAnswerIndex: null,
    );

    ref.read(timerProvider.notifier).start();
  }

  Future<void> skip(WidgetRef ref, {bool countAttempt = true}) async {
    if (state.currentIndex >= state.questions.length) return;

    final correctIndex = state.questions[state.currentIndex].answerIndex;

    state = state.copyWith(
      correctAnswerIndex: correctIndex,
      attemptedQuestion: countAttempt
          ? state.attemptedQuestion + 1
          : state.attemptedQuestion,
      color: Colors.orange.shade300,
    );
    ref.read(timerProvider.notifier).reset();
    await next(ref);
  }

  void onTimeout(WidgetRef ref) {
    skip(ref, countAttempt: true);
  }

  void reset(WidgetRef ref) {
    state = QuizState(
      questions: [],
      currentIndex: 0,
      score: 0,
      attemptedQuestion: 0,
      color: primaryColor,
      correctAnswerIndex: null,
    );
    ref.read(timerProvider.notifier).reset();
  }

  void resume(
    List<Question> loadedQuestions,
    int index,
    int scr,
    int attQuestion,
    WidgetRef ref,
  ) {
    state = state.copyWith(
      questions: loadedQuestions,
      currentIndex: index,
      score: scr,
      attemptedQuestion: attQuestion,
      color: primaryColor,
      correctAnswerIndex: null,
    );
    ref.read(timerProvider.notifier).start();
  }
}

final quizProvider = StateNotifierProvider<QuizController, QuizState>(
  (ref) => QuizController(),
);
