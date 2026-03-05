import 'package:equatable/equatable.dart';

/// Accessibility preferences for a child.
class AccessibilitySettings extends Equatable {
  final bool dyslexicFont;
  final double fontSize;
  final String bgColor; // 'Cream', 'Soft Yellow', 'Soft Blue', 'White'
  final bool highContrast;
  final double letterSpacing;
  final double wordSpacing;
  final double ttsSpeed;
  final double lineHeight;

  const AccessibilitySettings({
    this.dyslexicFont = false,
    this.fontSize = 22.0,
    this.bgColor = 'Cream',
    this.highContrast = false,
    this.letterSpacing = 0.05,
    this.wordSpacing = 2.0,
    this.ttsSpeed = 0.45,
    this.lineHeight = 1.7,
  });

  AccessibilitySettings copyWith({
    bool? dyslexicFont,
    double? fontSize,
    String? bgColor,
    bool? highContrast,
    double? letterSpacing,
    double? wordSpacing,
    double? ttsSpeed,
    double? lineHeight,
  }) {
    return AccessibilitySettings(
      dyslexicFont: dyslexicFont ?? this.dyslexicFont,
      fontSize: fontSize ?? this.fontSize,
      bgColor: bgColor ?? this.bgColor,
      highContrast: highContrast ?? this.highContrast,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      wordSpacing: wordSpacing ?? this.wordSpacing,
      ttsSpeed: ttsSpeed ?? this.ttsSpeed,
      lineHeight: lineHeight ?? this.lineHeight,
    );
  }

  @override
  List<Object?> get props => [
    dyslexicFont,
    fontSize,
    bgColor,
    highContrast,
    letterSpacing,
    wordSpacing,
    ttsSpeed,
    lineHeight,
  ];
}
