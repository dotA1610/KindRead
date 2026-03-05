/// KindRead app-wide constants.
class AppConstants {
  AppConstants._();

  // ── XP & Progression ──
  static const int xpPerStar = 20;
  static const int maxStarsPerLesson = 3;
  static const int xpPerLesson = xpPerStar * maxStarsPerLesson; // 60
  static const int xpPerLevel = 1000;
  static const int xpBonusStreak = 10;

  // ── Difficulty ──
  static const String difficultyEasy = 'easy';
  static const String difficultyMedium = 'medium';
  static const String difficultyHard = 'hard';

  // ── Lesson types ──
  static const String lessonReading = 'reading';
  static const String lessonWriting = 'writing';
  static const String lessonPhonics = 'phonics';

  // ── Accessibility defaults ──
  static const double defaultFontSize = 22.0;
  static const double minFontSize = 16.0;
  static const double maxFontSize = 36.0;
  static const double defaultLetterSpacing = 0.05;
  static const double wideLetterSpacing = 0.1;
  static const double defaultWordSpacing = 2.0;
  static const double wideWordSpacing = 6.0;
  static const double defaultTtsSpeed = 0.45;
  static const double minTtsSpeed = 0.2;
  static const double maxTtsSpeed = 0.8;
  static const double defaultLineHeight = 1.7;

  // ── PIN ──
  static const int pinLength = 4;

  // ── Durations ──
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 400);
  static const Duration animationSlow = Duration(milliseconds: 800);
  static const Duration splashDuration = Duration(seconds: 2);

  // ── Sizing ──
  static const double minTapTarget = 44.0;
  static const double borderRadius = 16.0;
  static const double borderRadiusLarge = 20.0;
  static const double sidebarWidth = 240.0;
  static const double maxContentWidth = 1200.0;
}
