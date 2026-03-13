import 'package:flutter/material.dart';

import 'pixel_text_style.dart';

class RetroTheme {
  const RetroTheme._();

  // GBA-era warm palette
  static const Color bgDark = Color(0xFF18202C);
  static const Color bgMid = Color(0xFF2A3444);
  static const Color panel = Color(0xFF384858);
  static const Color border = Color(0xFF5A6A7A);
  static const Color cream = Color(0xFFF8F0D8);
  static const Color creamDark = Color(0xFFE8D8B0);
  static const Color accent = Color(0xFFF8B830);
  static const Color accentSoft = Color(0xFFD89020);
  static const Color textLight = Color(0xFFF8F0D8);
  static const Color textDark = Color(0xFF18202C);
  static const Color hp = Color(0xFF58B858);
  static const Color hpDeep = Color(0xFF389038);
  static const Color alert = Color(0xFFE85848);
  static const Color water = Color(0xFF58A0E8);
  static const Color fire = Color(0xFFF87830);

  static ThemeData get theme {
    const ColorScheme scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: accent,
      onPrimary: textDark,
      secondary: hp,
      onSecondary: textDark,
      error: alert,
      onError: cream,
      surface: panel,
      onSurface: textLight,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: bgDark,
      fontFamily: 'PixelFont',
      textTheme: TextTheme(
        headlineMedium: PixelTextStyle.screenTitle,
        headlineSmall: PixelTextStyle.sectionTitle,
        bodyLarge: PixelTextStyle.body,
        bodyMedium: PixelTextStyle.body,
        labelLarge: PixelTextStyle.button,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgDark,
        foregroundColor: cream,
        centerTitle: true,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: panel,
        contentTextStyle: PixelTextStyle.body,
      ),
      cardTheme: CardTheme(
        color: panel,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: const BorderSide(color: border, width: 2),
        ),
      ),
    );
  }
}
