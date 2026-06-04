import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

//  Burgundy & Gold
// class AppColors {
//   static const Color burgundyDark = Color(0xFF3A0F12);
//   static const Color burgundyMid = Color(0xFF5D1013);
//   static const Color burgundyLight = Color(0xFF7A1A1C);
//   static const Color goldAccent = Color(0xFFD4AF37);
//   static const Color textSoftWhite = Color(0xFFECECEC);
//   static const Color textMuted = Color(0xFFB8B8B8);
//   static const Color border = Color(0xFF333333);
// }

// Slate & Soft Blue
// class AppColors {
//   static const Color burgundyDark = Color(0xFF1F2933);
//   static const Color burgundyMid = Color(0xFF2E3A46);
//   static const Color burgundyLight = Color(0xFF3E4C59);
//   static const Color goldAccent = Color(0xFF4F9DFF);
//   static const Color textSoftWhite = Color(0xFFECEFF1);
//   static const Color textMuted = Color(0xFFAAB4BE);
//   static const Color border = Color(0xFF3A4A5A);
// }

// Navy & Gold
class AppColors {
  static const Color burgundyDark = Color(0xFF0F1C2E);
  static const Color burgundyMid = Color(0xFF16263C);
  static const Color burgundyLight = Color(0xFF1E3454);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textSoftWhite = Color(0xFFE8EEF6);
  static const Color textMuted = Color(0xFF9FA8B2);
  static const Color border = Color(0xFF2A3A52);
}


final appTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.burgundyDark,

  textTheme: GoogleFonts.almaraiTextTheme(
    ThemeData.dark().textTheme,
  ).apply(
    bodyColor: AppColors.textSoftWhite,
    displayColor: AppColors.textSoftWhite,
  ),
  fontFamily: GoogleFonts.almarai().fontFamily,

);