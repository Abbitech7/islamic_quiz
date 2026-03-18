import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';
import 'package:islamic_quiz/screens/start.dart';
import 'package:islamic_quiz/widgets/gasture_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});
  Future<void> _setLanguage(BuildContext context, String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', langCode);
    await context.setLocale(Locale(langCode));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => StartScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: primaryColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('pick_language'.tr(), style: theme.headlineLarge),
                SizedBox(height: 24),
                GastureButton(
                  icon: Icons.language,
                  text: 'English',
                  onTab: () => _setLanguage(context, 'en'),
                ),
                SizedBox(height: 16),
                GastureButton(
                  icon: Icons.language,
                  text: 'العربية',
                  onTab: () => _setLanguage(context, 'ar'),
                ),
                SizedBox(height: 16),
                GastureButton(
                  icon: Icons.language,
                  text: 'አማርኛ',
                  onTab: () => _setLanguage(context, 'am'),
                ),
                SizedBox(height: 16),
                GastureButton(
                  icon: Icons.language,
                  text: 'Afaan Oromoo',
                  onTab: () => _setLanguage(context, 'om'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
