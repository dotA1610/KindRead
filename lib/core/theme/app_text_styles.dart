import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// KindRead text styles — Nunito (primary) + OpenDyslexic (accessibility).
/// Minimum body font size: 18px.  Line height: 1.6–1.8.
class AppTextStyles {
  AppTextStyles._();

  // ── Base font families ──
  static String get _nunitoFamily => GoogleFonts.nunito().fontFamily!;
  static const String _dyslexicFamily = 'OpenDyslexic';

  /// Get the correct font family based on accessibility setting.
  static String fontFamily({bool dyslexicFont = false}) =>
      dyslexicFont ? _dyslexicFamily : _nunitoFamily;

  // ── Headings ──

  static TextStyle heading1({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
    height: 1.3,
    letterSpacing: 0.02,
  );

  static TextStyle heading2({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
    height: 1.4,
    letterSpacing: 0.02,
  );

  static TextStyle heading3({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
    height: 1.5,
    letterSpacing: 0.03,
  );

  // ── Body ──

  static TextStyle bodyLarge({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: AppColors.textDark,
    height: 1.8,
    letterSpacing: 0.05,
  );

  static TextStyle body({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.textDark,
    height: 1.7,
    letterSpacing: 0.05,
  );

  static TextStyle bodySmall({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSoft,
    height: 1.6,
    letterSpacing: 0.05,
  );

  // ── Labels ──

  static TextStyle label({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textSoft,
    height: 1.4,
    letterSpacing: 0.08,
  );

  static TextStyle labelLarge({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
    height: 1.4,
    letterSpacing: 0.05,
  );

  // ── Button ──

  static TextStyle button({bool dyslexicFont = false}) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
    height: 1.2,
    letterSpacing: 0.05,
  );

  // ── Reading passage ──

  static TextStyle passage({
    bool dyslexicFont = false,
    double fontSize = 22,
    double letterSpacing = 0.05,
    double wordSpacing = 2.0,
  }) => TextStyle(
    fontFamily: fontFamily(dyslexicFont: dyslexicFont),
    fontSize: fontSize,
    fontWeight: FontWeight.w400,
    color: AppColors.textDark,
    height: 1.8,
    letterSpacing: letterSpacing,
    wordSpacing: wordSpacing,
  );
}
