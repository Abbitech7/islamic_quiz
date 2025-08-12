import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:islamic_quiz/screens/splash.dart';
import 'package:islamic_quiz/core/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedLang = prefs.getString('lang') ?? 'en';

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
        path: 'assets/l10n',
        fallbackLocale: const Locale('en'),
        startLocale: Locale(savedLang),
        child: const IslamicQuiz(),
      ),
    ),
  );
}

class IslamicQuiz extends StatelessWidget {
  const IslamicQuiz({super.key});

  @override
  Widget build(BuildContext context) {
    final effectiveMaterialLocale = context.locale.languageCode == 'om'
        ? const Locale('en')
        : context.locale;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: effectiveMaterialLocale,
      home: const Splash(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(1.0), devicePixelRatio: 1.0),
        child: child!,
      ),
    );
  }
}
