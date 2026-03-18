import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/models/bookmark_model.dart';
import 'package:islamic_quiz/models/question_model.dart';
import 'package:islamic_quiz/screens/result_screen.dart';
import 'package:islamic_quiz/widgets/quiz_content.dart';
import 'package:islamic_quiz/provider/quiz_provider.dart';

class BookmarkScreen extends ConsumerStatefulWidget {
  const BookmarkScreen({super.key});

  @override
  ConsumerState<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends ConsumerState<BookmarkScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late PageController _pageController;
  bool hasAnswered = false;
  int? selectedIndex;
  bool _isBookmarked = false;
  bool isLoading = true;

  final List<Question> _bookmarkedQuestions = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadBookmarkedQuestions();
    _controller = AnimationController(vsync: this);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarkedQuestions() async {
    final bookmarkedQuestions = await BookmarkModel.getBookmarks();

    setState(() {
      _bookmarkedQuestions.clear();
      _bookmarkedQuestions.addAll(bookmarkedQuestions);
      isLoading = false;
    });
    ref
        .read(quizProvider.notifier)
        .loadQuestions(bookmarkedQuestions, 0, 0, 0, ref);
    if (_bookmarkedQuestions.isNotEmpty) {
      _loadBookmarkStatus(_bookmarkedQuestions.first.id);
    }
  }

  Future<void> _loadBookmarkStatus(int quizId) async {
    final status = await BookmarkModel.isBookmarked(quizId);
    setState(() => _isBookmarked = status);
  }

  Future<void> _toggleBookmark(Question question) async {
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
      MaterialPageRoute(
        builder: (ctx) => const ResultScreen(source: 'bookmark'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 5,
        shadowColor: const Color(0xFF000000),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('bookmark'.tr(), style: theme.textTheme.headlineSmall),
      ),
      body: _bookmarkedQuestions.isNotEmpty
          ? QuizContent(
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

                  await Future.delayed(const Duration(seconds: 1));
                  ref.read(quizProvider.notifier).answer(value);

                  if (_currentIndex + 1 < _bookmarkedQuestions.length) {
                    setState(() {
                      _currentIndex++;
                      selectedIndex = null;
                      hasAnswered = false;
                    });
                    ref.read(quizProvider.notifier).next(ref);
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                    _loadBookmarkStatus(_bookmarkedQuestions[_currentIndex].id);
                  } else {
                    _goToResultScreen();
                  }
                }
              },

              onFinished: () {
                if (_currentIndex + 1 < _bookmarkedQuestions.length) {
                  ref.read(quizProvider.notifier).onTimeout(ref);
                  setState(() {
                    _currentIndex++;
                    selectedIndex = null;
                    hasAnswered = false;
                  });
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                  _loadBookmarkStatus(_bookmarkedQuestions[_currentIndex].id);
                } else {
                  _goToResultScreen();
                }
              },

              onPressed: () {
                if (_currentIndex + 1 < _bookmarkedQuestions.length) {
                  ref.read(quizProvider.notifier).skip(ref);
                  setState(() {
                    _currentIndex++;
                    selectedIndex = null;
                    hasAnswered = false;
                  });
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                  _loadBookmarkStatus(_bookmarkedQuestions[_currentIndex].id);
                } else {
                  _goToResultScreen();
                }
              },
              onPrev: () {
                if (_currentIndex > 0) {
                  ref.read(quizProvider.notifier).prev(ref);
                  setState(() {
                    _currentIndex--;
                    selectedIndex = null;
                    hasAnswered = false;
                  });
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                  _loadBookmarkStatus(_bookmarkedQuestions[_currentIndex].id);
                } else {
                  return;
                }
              },

              onTapped: _goToResultScreen,

              questionLength: _bookmarkedQuestions.length,
              questions: _bookmarkedQuestions,
              selectedIndex: selectedIndex ?? -1,
              toggleBookmark: _toggleBookmark,
              correctAnsweIndex: _bookmarkedQuestions.isNotEmpty
                  ? _bookmarkedQuestions[_currentIndex].answerIndex
                  : -1,
            )
          : Center(
              child: Text(
                "Empty Bookmark",
                style: theme.textTheme.headlineLarge,
              ),
            ),
    );
  }
}
