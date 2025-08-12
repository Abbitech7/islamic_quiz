import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/models/question_model.dart';
import 'package:islamic_quiz/models/timer_model.dart';
import 'package:islamic_quiz/widgets/icons_widget.dart';
import 'package:islamic_quiz/widgets/timer_widget.dart';

class QuizContent extends StatefulWidget {
  final PageController pageController;
  final int questionLength;
  final Function(int quizId) loadBookmarkStatus;
  final List<Question> questions;
  final VoidCallback onFinished;
  final bool hasAnswered;
  final int selectedIndex;
  final Future<void> Function(int index) onChanged;
  final Function(Question question) toggleBookmark;
  final bool isBookmarked;
  final VoidCallback onPressed;
  final VoidCallback onTapped;
  final int? correctAnsweIndex;

  const QuizContent({
    super.key,
    required this.pageController,
    required this.hasAnswered,
    required this.isBookmarked,
    required this.loadBookmarkStatus,
    required this.onChanged,
    required this.onFinished,
    required this.onPressed,
    required this.onTapped,
    required this.questionLength,
    required this.questions,
    required this.selectedIndex,
    required this.toggleBookmark,
    required this.correctAnsweIndex,
  });

  @override
  State<QuizContent> createState() => _QuizContentState();
}

class _QuizContentState extends State<QuizContent> {
  int? totalSeconds;

  @override
  void initState() {
    super.initState();
    _loadTimer();
  }

  int? _totalSeconds;

  Future<void> _loadTimer() async {
    final seconds = await TimerModel.getTimer();
    setState(() {
      _totalSeconds = seconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final theme = Theme.of(context);

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth > 600;
          final screenHeight = constraints.maxHeight;
          final basePadding = isTablet ? 32.0 : 12.0;

          return Padding(
            padding: EdgeInsets.all(basePadding),
            child: PageView.builder(
              controller: widget.pageController,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.questionLength,
              itemBuilder: (context, index) {
                final question = widget.questions[index];
                widget.loadBookmarkStatus(question.id);

                return ConstrainedBox(
                  constraints: BoxConstraints(minHeight: screenHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Card(
                          color: secondaryColor,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 20,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Image.asset(
                                  'assets/icons/Islamic_Quiz.png',
                                  height: 50,
                                ),
                                Text(
                                  '${'question'.tr()} ${question.id}',
                                  style: theme.textTheme.headlineLarge
                                      ?.copyWith(
                                        fontSize: isTablet ? 32.0 : 24.0,
                                      ),
                                ),
                                TimerWidget(
                                  onFinished: widget.onFinished,
                                  totalSeconds: _totalSeconds ?? 15,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Card(
                          color: secondaryColor,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 20,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  question.questions[lang]!,
                                  style: theme.textTheme.headlineLarge
                                      ?.copyWith(
                                        fontSize: isTablet ? 32.0 : 24.0,
                                      ),
                                ),
                                const SizedBox(height: 24),
                                ...List.generate(
                                  question.options[lang]!.length,
                                  (optIndex) {
                                    final isCorrectAnswer =
                                        widget.correctAnsweIndex == optIndex;
                                    final isSelected =
                                        widget.selectedIndex == optIndex;
                                    return AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 500,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 5,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: widget.hasAnswered
                                            ? (isCorrectAnswer
                                                  ? Colors.green.shade300
                                                  : isSelected
                                                  ? Colors.red.shade300
                                                  : null)
                                            : null,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: ListTile(
                                        title: Text(
                                          question.options[lang]![optIndex],
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        leading: Radio<int>(
                                          value: optIndex,
                                          groupValue: widget.selectedIndex,
                                          activeColor: Colors.white,
                                          fillColor:
                                              WidgetStateProperty.resolveWith<
                                                Color
                                              >((states) {
                                                if (states.contains(
                                                  WidgetState.selected,
                                                )) {
                                                  return Colors.white;
                                                }
                                                return Colors.orange;
                                              }),
                                          onChanged: (val) {
                                            if (val != null) {
                                              widget.onChanged(val);
                                            }
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // Bottom Buttons
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 5,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      IconButtons(
                                        onPressed: () {
                                          widget.toggleBookmark(question);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                widget.isBookmarked
                                                    ? 'bookmarkremoved'.tr()
                                                    : 'bookmarksaved'.tr(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                              backgroundColor: secondaryColor,
                                            ),
                                          );
                                        },
                                        icon: Icons.bookmark,
                                        color: widget.isBookmarked
                                            ? Colors.purple
                                            : Colors.white,
                                      ),
                                      IconButtons(
                                        icon: Icons.double_arrow,
                                        onPressed: widget.onPressed,
                                        color: Colors.white,
                                      ),
                                      ElevatedButton(
                                        onPressed: widget.onTapped,
                                        child: Text(
                                          'stop'.tr(),
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            color: primaryColor,
                                            fontSize: 24,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
