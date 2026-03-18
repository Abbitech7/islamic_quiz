import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/models/bookmark_model.dart';
import 'package:islamic_quiz/models/question_model.dart';
import 'package:islamic_quiz/provider/quiz_provider.dart';
import 'package:islamic_quiz/screens/result_screen.dart';
import 'package:islamic_quiz/utility/question_loader.dart';
import 'package:islamic_quiz/widgets/quiz_content.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.isResume,
    required this.isRestored,
  });
  final bool isResume;
  final bool isRestored;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late PageController _pageController;
  bool isLoading = true;
  int? selectedIndex;
  bool hasAnswered = false;
  bool _isBookmarked = false;
  int savedIndex = 0;
  int savedScore = 0;
  int attempt = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);

    _resume().then((_) {
      _pageController = PageController(
        initialPage: !widget.isRestored ? savedIndex : 0,
      );

      loadQuestions().then((loaded) {
        if (!widget.isResume) {
          ref.read(quizProvider.notifier).loadQuestions(loaded, 0, 0, 0, ref);
        } else {
          ref
              .read(quizProvider.notifier)
              .loadQuestions(loaded, savedIndex, savedScore, attempt, ref);
        }
        setState(() => isLoading = false);
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _resume() async {
    final data = await BookmarkModel.getScore();
    if (data != null) {
      setState(() {
        savedIndex = data[BookmarkModel.keyQuestionIndex];
        attempt = data[BookmarkModel.keyAttemptedQue];
        savedScore = data[BookmarkModel.keyScore];
      });
    } else {
      return;
    }
  }

  Future<void> _loadBookmarkStatus(int quizId) async {
    final exists = await BookmarkModel.isBookmarked(quizId);
    setState(() => _isBookmarked = exists);
  }

  Future<void> _toggleBookmar(Question question) async {
    if (_isBookmarked) {
      await BookmarkModel.removeBookmark(question.id);
    } else {
      await BookmarkModel.saveBookmark(question: question);
    }
    setState(() {
      _isBookmarked = !_isBookmarked;
    });
  }

  void _goToResultScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => const ResultScreen(source: 'quiz')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(quizProvider);
    final theme = Theme.of(context);

    if (isLoading ||
        quiz.questions.isEmpty ||
        quiz.currentIndex >= quiz.questions.length) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 5,
        shadowColor: const Color(0xFF000000),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('questions'.tr(), style: theme.textTheme.headlineSmall),
      ),
     
      body: Center(
        child: QuizContent(
          pageController: _pageController,
          hasAnswered: hasAnswered,
          isBookmarked: _isBookmarked,
          loadBookmarkStatus: _loadBookmarkStatus,
          onChanged: (value) async {
            if (!hasAnswered) {
              setState(() {
                selectedIndex = value;
                hasAnswered = true;
              });
        
              ref.read(quizProvider.notifier).answer(value);
              await Future.delayed(const Duration(seconds: 1));
        
              if (quiz.currentIndex + 1 < quiz.questions.length) {
                ref.read(quizProvider.notifier).next(ref);
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
                _loadBookmarkStatus(quiz.questions[quiz.currentIndex].id);
                setState(() {
                  selectedIndex = null;
                  hasAnswered = false;
                });
              } else {
                _goToResultScreen();
              }
            }
          },
          onFinished: () {
            if (quiz.currentIndex + 1 < quiz.questions.length) {
              ref.read(quizProvider.notifier).onTimeout(ref);
              _pageController.nextPage(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              );
              _loadBookmarkStatus(quiz.questions[quiz.currentIndex].id);
            } else {
              _goToResultScreen();
            }
            setState(() {
              selectedIndex = null;
              hasAnswered = false;
            });
          },
          onPressed: () {
            if (quiz.currentIndex + 1 < quiz.questions.length) {
              ref.read(quizProvider.notifier).skip(ref);
              _pageController.nextPage(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              );
              _loadBookmarkStatus(quiz.questions[quiz.currentIndex].id);
            } else {
              _goToResultScreen();
            }
            setState(() {
              selectedIndex = null;
              hasAnswered = false;
            });
          },
          onPrev: () {
            if (quiz.currentIndex > 0) {
              ref.read(quizProvider.notifier).prev(ref);
              _pageController.previousPage(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              );
              _loadBookmarkStatus(quiz.questions[quiz.currentIndex].id);
            } else {
              return;
            }
            setState(() {
              selectedIndex = null;
              hasAnswered = false;
            });
          },
          onTapped: () {
            _goToResultScreen();
            BookmarkModel.saveScore(
              attemptedQue: quiz.attemptedQuestion,
              score: quiz.score,
              questionIndex: quiz.currentIndex,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('quizsave'.tr()),
                backgroundColor: secondaryColor,
              ),
            );
          },
          questionLength: quiz.questions.length,
          questions: quiz.questions,
          selectedIndex: selectedIndex ?? -1,
          toggleBookmark: _toggleBookmar,
          correctAnsweIndex: quiz.correctAnswerIndex,
        ),
      ),
    );
  }
}
