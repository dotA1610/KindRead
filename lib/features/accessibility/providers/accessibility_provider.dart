import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../accessibility/models/accessibility_settings.dart';

/// Accessibility settings provider — one of the most important providers.
/// Every screen reads from this to determine font, size, spacing, contrast, etc.
final accessibilityProvider =
    StateNotifierProvider<AccessibilityNotifier, AccessibilitySettings>(
      (ref) => AccessibilityNotifier(),
    );

class AccessibilityNotifier extends StateNotifier<AccessibilitySettings> {
  AccessibilityNotifier() : super(const AccessibilitySettings());

  void toggleDyslexicFont() {
    state = state.copyWith(dyslexicFont: !state.dyslexicFont);
  }

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size.clamp(16.0, 36.0));
  }

  void setBgColor(String color) {
    state = state.copyWith(bgColor: color);
  }

  void toggleHighContrast() {
    state = state.copyWith(highContrast: !state.highContrast);
  }

  void setLetterSpacing(double spacing) {
    state = state.copyWith(letterSpacing: spacing);
  }

  void setWordSpacing(double spacing) {
    state = state.copyWith(wordSpacing: spacing);
  }

  void setTtsSpeed(double speed) {
    state = state.copyWith(ttsSpeed: speed.clamp(0.2, 0.8));
  }

  void setLineHeight(double height) {
    state = state.copyWith(lineHeight: height.clamp(1.2, 2.5));
  }

  void reset() {
    state = const AccessibilitySettings();
  }
}
