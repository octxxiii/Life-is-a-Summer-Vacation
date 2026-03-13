import 'package:flutter/material.dart';

import 'retro_theme.dart';

class PixelTextStyle {
  const PixelTextStyle._();

  static const TextStyle screenTitle = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.cream,
    fontSize: 18,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.2,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.cream,
    fontSize: 14,
    fontWeight: FontWeight.bold,
    letterSpacing: 1,
  );

  static const TextStyle body = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.cream,
    fontSize: 11,
    height: 1.5,
  );

  static const TextStyle button = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.textDark,
    fontSize: 11,
    fontWeight: FontWeight.bold,
    letterSpacing: 1,
  );

  static const TextStyle timer = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.cream,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: 2,
  );

  static const TextStyle overtime = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.fire,
    fontSize: 22,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.6,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.border,
    fontSize: 10,
    fontWeight: FontWeight.bold,
    letterSpacing: 1,
  );

  static const TextStyle tag = TextStyle(
    fontFamily: 'PixelFont',
    fontFamilyFallback: <String>['monospace'],
    color: RetroTheme.accent,
    fontSize: 10,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.2,
  );
}
