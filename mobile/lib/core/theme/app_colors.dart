import 'package:flutter/material.dart';

/// Brand and hand-picked accent colors referenced by the theme and feature
/// widgets. The Material 3 [ColorScheme] is derived from [brandSeed]; anything
/// outside that scheme — skill accents, streak/progress badges, social brand
/// marks — lives here so feature widgets never hardcode hex literals.
abstract class AppColors {
  // Primary brand — indigo conveys trust + finance
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF3730A3);
  static const Color primarySoft = Color(0xFFEEF2FF);

  // Secondary / accent
  static const Color secondary = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF34D399);
  static const Color secondaryDark = Color(0xFF047857);
  static const Color secondarySoft = Color(0xFFD1FAE5);

  static const Color accent = Color(0xFFF59E0B);
  static const Color accentSoft = Color(0xFFFEF3C7);

  // ---- Brand --------------------------------------------------------------

  static const Color brandSeed = Color(0xFF3A6FF8);

  // ---- Skill-track accents -----------------------------------------------
  // Used by the Overview dashboard's skill cards and the Study lesson list.
  // `skillGrammar` intentionally matches [brandSeed] (grammar is the "primary"
  // skill in the visual hierarchy).

  static const Color skillGrammar = brandSeed;
  static const Color skillVocabulary = Color(0xFF00A86B);
  static const Color skillListeningSpeaking = Color(0xFFF59E0B);
  static const Color skillReading = Color(0xFFEF4444);
  static const Color skillWriting = Color(0xFF8B5CF6);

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

  // ---- Learning-path unit accents (cycle per unit index) -----------------

  static const List<(Color, Color)> unitAccents = [
    (Color(0xFF14C2A3), Color(0xFF0FA086)), // teal
    (Color(0xFFFF6B6B), Color(0xFFE54C4C)), // coral
    (Color(0xFF8B5CF6), Color(0xFF6E3FE0)), // violet
    (Color(0xFF38BDF8), Color(0xFF1C9FE0)), // sky
  ];

  static const Color unitAmber = Color(0xFFFFB020);
  static const Color unitAmberDark = Color(0xFFE08E00);

  // ---- Social provider brand colors --------------------------------------

  static const Color googleBrand = Color(0xFFDB4437);
  static const Color facebookBrand = Color(0xFF1877F2);
}