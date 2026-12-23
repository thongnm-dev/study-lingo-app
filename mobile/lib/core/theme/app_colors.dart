import 'package:flutter/material.dart';

/// Accent colors outside the theme: gamification badges, settings tiles and
/// social brand marks. Brand and status colors come from the active theme, see
/// `brand.dart` and `app_palette.dart`.
abstract class AppColors {
  // ---- Progress / gamification accents -----------------------------------
  // Streak fire orange and daily-goal green appear on the profile stats row
  // and the reminders/notifications tile in Settings (same warm orange).

  static const Color streak = Color(0xFFFF9600);
  static const Color dailyGoal = Color(0xFF58CC02);

  // ---- Settings tile accents ---------------------------------------------

  static const Color settingsLanguage = Color(0xFF2EC4B6);
  static const Color settingsEmail = Color(0xFF1CB0F6);
  static const Color settingsPrivacy = Color(0xFFA560F0);
  static const Color settingsRate = Color(0xFFFFC800);

  // ---- Learning-path rewards ---------------------------------------------

  static const Color unitAmber = Color(0xFFFFB020);
  static const Color unitAmberDark = Color(0xFFE08E00);

  // ---- Social provider brand colors --------------------------------------

  static const Color googleBrand = Color(0xFFDB4437);
  static const Color facebookBrand = Color(0xFF1877F2);
}
