import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:islamic_quiz/screens/splash.dart';
import 'package:islamic_quiz/core/theme.dart';
import 'package:islamic_quiz/utility/show_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  const AndroidInitializationSettings androidInitializationSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: androidInitializationSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
}

Future<void> initTimeZone() async {
  tzdata.initializeTimeZones();
  String name = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(name));
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initTimeZone();
  await initNotifications();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedLang = prefs.getString('lang') ?? 'en';
  final isNotificationOn = prefs.getBool('isNotificationOn') ?? true;

  if (isNotificationOn) {
    await showNotifications();
  } else {
    await flutterLocalNotificationsPlugin.cancelAll();
  }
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
        supportedLocales: const [
          Locale('en'),
          Locale('ar'),
          Locale('am'),
          Locale('om'),
        ],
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
