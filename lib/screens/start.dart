import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/models/bookmark_model.dart';
import 'package:islamic_quiz/screens/bookmark_screen.dart';
import 'package:islamic_quiz/screens/quiz_screen.dart';
import 'package:islamic_quiz/screens/settings.dart';
import 'package:islamic_quiz/widgets/gasture_button.dart';

class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({super.key});

  @override
  ConsumerState<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends ConsumerState<StartScreen>
    with TickerProviderStateMixin {
  late final AnimationController _btn1Controller;
  late final AnimationController _btn2Controller;
  late final AnimationController _btn3Controller;
  late final Animation<Offset> _btn1Offset;
  late final Animation<Offset> _btn2Offset;
  late final Animation<Offset> _btn3Offset;

  @override
  void initState() {
    super.initState();
    _btn1Controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );

    _btn2Controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );

    _btn3Controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 600),
    );
    _btn1Offset = Tween<Offset>(begin: Offset(0, -3), end: Offset.zero).animate(
      CurvedAnimation(parent: _btn1Controller, curve: Curves.bounceOut),
    );
    _btn2Offset = Tween<Offset>(begin: Offset(0, -3), end: Offset.zero).animate(
      CurvedAnimation(parent: _btn2Controller, curve: Curves.bounceOut),
    );
    _btn3Offset = Tween<Offset>(begin: Offset(0, -3), end: Offset.zero).animate(
      CurvedAnimation(parent: _btn3Controller, curve: Curves.bounceOut),
    );
    _startAnimations();
  }

  Future<void> _startAnimations() async {
    await Future.delayed(Duration(milliseconds: 200));
    _btn1Controller.forward();
    await Future.delayed(Duration(milliseconds: 200));
    _btn2Controller.forward();
    await Future.delayed(Duration(milliseconds: 200));
    _btn3Controller.forward();
  }

  @override
  void dispose() {
    _btn1Controller.dispose();
    _btn2Controller.dispose();
    _btn3Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 5,
        shadowColor: const Color(0xFF000000),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('Islamic Quiz', style: theme.textTheme.headlineSmall),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/icons/Islamic_Quiz.png',
                    height: 200,
                  ),
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    color: containerBg,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'welcome'.tr(),
                            style: theme.textTheme.headlineMedium,
                            textAlign: TextAlign.left,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'message'.tr(),
                            style: theme.textTheme.bodyLarge,
                            textAlign: TextAlign.left,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SlideTransition(
                    position: _btn1Offset,
                    child: GastureButton(
                      icon: Icons.play_arrow,
                      text: 'startbtn'.tr(),
                      onTab: () async {
                        final savedData = await BookmarkModel.getScore();
                        if (savedData != null) {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: containerBg,
                              title: Text(
                                'resume'.tr(),
                                style: theme.textTheme.headlineMedium,
                              ),
                              content: Text(
                                'resume_msg'.tr(),
                                style: theme.textTheme.bodyLarge,
                              ),
                              actions: [
                                ElevatedButton(
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.all(
                                      Colors.white24,
                                    ),
                                  ),
                                  onPressed: () async {
                                    await BookmarkModel.clearScore();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => QuizScreen(
                                          isResume: false,
                                          isRestored: true,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'startnew'.tr(),
                                    style: TextStyle(color: Colors.black),
                                  ),
                                ),
                                ElevatedButton(
                                  style: ButtonStyle(
                                    backgroundColor: WidgetStateProperty.all(
                                      secondaryColor,
                                    ),
                                  ),
                                  onPressed: () async {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => QuizScreen(
                                          isResume: true,
                                          isRestored: false,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    'continue'.tr(),
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  QuizScreen(isResume: false, isRestored: true),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SlideTransition(
                    position: _btn2Offset,
                    child: GastureButton(
                      icon: Icons.bookmark,
                      text: 'bookmark'.tr(),
                      onTab: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (ctx) => BookmarkScreen()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SlideTransition(
                    position: _btn3Offset,
                    child: GastureButton(
                      icon: Icons.settings,
                      text: 'setting'.tr(),
                      onTab: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (ctx) => Settings()),
                          (Route<dynamic> route) => false,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
