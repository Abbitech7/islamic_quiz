import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/screens/about.dart';
import 'package:islamic_quiz/screens/bookmark_screen.dart';
import 'package:islamic_quiz/screens/settings.dart';
import 'package:islamic_quiz/screens/start.dart';

class BottomSheets extends StatelessWidget {
  const BottomSheets({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: secondaryColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildIcon(context, Icons.home, () => _goTo(context, StartScreen())),
          _buildIcon(
            context,
            Icons.bookmark,
            () => _goTo(context, BookmarkScreen()),
          ),
          _buildIcon(context, Icons.info, () => _goTo(context, About())),
          _buildIcon(context, Icons.settings, () => _goTo(context, Settings())),
        ],
      ),
    );
  }

  Widget _buildIcon(BuildContext context, IconData icon, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, color: Colors.white, size: 28),
      onPressed: onTap,
      splashRadius: 28,
    );
  }

  void _goTo(BuildContext context, Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => screen),
    );
  }
}
