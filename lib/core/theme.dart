import 'package:flutter/material.dart';
import 'package:islamic_quiz/core/constants.dart';

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: primaryColor,
  fontFamily: 'Poppins',
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.bold,
      color: Colors.white,
      letterSpacing: 2,
    ),
    headlineMedium: TextStyle(
      fontSize: 25,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    ),
    bodyLarge: TextStyle(fontSize: 20, color: Colors.black54),
    headlineSmall: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 20,
      color: Colors.white,
    ),
  ),
);
