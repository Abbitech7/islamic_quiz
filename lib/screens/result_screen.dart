import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/provider/quiz_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:islamic_quiz/screens/bookmark_screen.dart';
import 'package:islamic_quiz/screens/quiz_screen.dart';
import 'package:islamic_quiz/screens/start.dart';
import 'package:islamic_quiz/widgets/gasture_button.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final String source;
  const ResultScreen({super.key, required this.source});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double scoreInPercent(int nominator, int denominator) {
    if (denominator == 0) return 0;
    return nominator / denominator;
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(quizProvider);
    final theme = Theme.of(context);
    final scorePercent = scoreInPercent(quiz.score, quiz.attemptedQuestion);
    final color = scorePercent > 0.7
        ? Colors.green.shade300
        : scorePercent >= 0.4
        ? Colors.orange.shade300
        : Colors.red.shade300;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 5,
        shadowColor: const Color(0xFF000000),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('result'.tr(), style: theme.textTheme.headlineSmall),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events, size: 200, color: Colors.white),
                Text(
                  "completed".tr().toUpperCase(),
                  style: theme.textTheme.headlineLarge,
                ),
                SizedBox(height: 16),
                Card(
                  color: containerBg,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text("score".tr(), style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(
                          "${quiz.score}/${quiz.attemptedQuestion}",
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: scorePercent),
                                duration: const Duration(seconds: 1),
                                builder: (context, value, _) {
                                  return LinearProgressIndicator(
                                    backgroundColor: Colors.grey.shade300,
                                    value: value,
                                    color: color,
                                    minHeight: 14,
                                    borderRadius: BorderRadius.circular(10),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "${(scorePercent * 100).toStringAsFixed(1)}%",
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Masha Allah', style: theme.textTheme.bodyLarge),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 10),
                GastureButton(
                  icon: Icons.refresh,
                  text: "tryagain".tr().toUpperCase(),
                  onTab: () {
                    if (widget.source == 'bookmark') {
                      ref.read(quizProvider.notifier).reset(ref);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => const BookmarkScreen(),
                        ),
                      );
                    } else {
                      ref.read(quizProvider.notifier).reset(ref);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => const QuizScreen(
                            isResume: false,
                            isRestored: true,
                          ),
                        ),
                      );
                    }
                  },
                ),

                SizedBox(height: 10),
                GastureButton(
                  icon: Icons.arrow_back,
                  text: "backtohome".tr().toUpperCase(),
                  onTab: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (ctx) => StartScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
