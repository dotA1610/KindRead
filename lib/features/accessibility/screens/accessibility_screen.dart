import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/accessibility_provider.dart';

/// Accessibility settings screen — font, size, spacing, contrast, TTS speed.
class AccessibilityScreen extends ConsumerWidget {
  const AccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a11y = ref.watch(accessibilityProvider);
    final notifier = ref.read(accessibilityProvider.notifier);
    final bgColor =
        AppColors.accessibilityBackgrounds[a11y.bgColor] ?? AppColors.bgCream;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Accessibility Settings'),
        actions: [
          TextButton(
            onPressed: () => notifier.reset(),
            child: const Text('Reset'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Preview ──
                _sectionTitle('Preview'),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Text(
                    'The brave little turtle walked slowly across the warm pond.',
                    style: TextStyle(
                      fontFamily: a11y.dyslexicFont ? 'OpenDyslexic' : null,
                      fontSize: a11y.fontSize,
                      letterSpacing: a11y.letterSpacing,
                      wordSpacing: a11y.wordSpacing,
                      height: a11y.lineHeight,
                      color:
                          a11y.highContrast ? Colors.black : AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // ── Font ──
                _sectionTitle('Font'),
                _toggleRow(
                  'Use Dyslexia-Friendly Font',
                  'OpenDyslexic — designed to improve readability',
                  a11y.dyslexicFont,
                  () => notifier.toggleDyslexicFont(),
                ),
                const SizedBox(height: 24),

                // ── Text Size ──
                _sectionTitle('Text Size'),
                Row(
                  children: [
                    const Text(
                      'A',
                      style: TextStyle(fontSize: 14, color: AppColors.textSoft),
                    ),
                    Expanded(
                      child: Slider(
                        value: a11y.fontSize,
                        min: AppConstants.minFontSize,
                        max: AppConstants.maxFontSize,
                        divisions: 20,
                        label: '${a11y.fontSize.round()}px',
                        onChanged: (v) => notifier.setFontSize(v),
                      ),
                    ),
                    const Text(
                      'A',
                      style: TextStyle(fontSize: 28, color: AppColors.textSoft),
                    ),
                  ],
                ),
                Center(
                  child: Text(
                    '${a11y.fontSize.round()}px',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Background Colour ──
                _sectionTitle('Background Colour'),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: AppColors.accessibilityBackgrounds.entries
                      .map(
                        (entry) => _colorOption(
                          entry.key,
                          entry.value,
                          a11y.bgColor == entry.key,
                          () => notifier.setBgColor(entry.key),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 24),

                // ── Letter Spacing ──
                _sectionTitle('Letter Spacing'),
                Slider(
                  value: a11y.letterSpacing,
                  min: 0.0,
                  max: 0.2,
                  divisions: 20,
                  label: a11y.letterSpacing.toStringAsFixed(2),
                  onChanged: (v) => notifier.setLetterSpacing(v),
                ),
                const SizedBox(height: 16),

                // ── Word Spacing ──
                _sectionTitle('Word Spacing'),
                Slider(
                  value: a11y.wordSpacing,
                  min: 0.0,
                  max: 10.0,
                  divisions: 20,
                  label: a11y.wordSpacing.toStringAsFixed(1),
                  onChanged: (v) => notifier.setWordSpacing(v),
                ),
                const SizedBox(height: 16),

                // ── Line Height ──
                _sectionTitle('Line Height'),
                Slider(
                  value: a11y.lineHeight,
                  min: 1.2,
                  max: 2.5,
                  divisions: 13,
                  label: a11y.lineHeight.toStringAsFixed(1),
                  onChanged: (v) => notifier.setLineHeight(v),
                ),
                const SizedBox(height: 24),

                // ── TTS Speed ──
                _sectionTitle('Text-to-Speech Speed'),
                Row(
                  children: [
                    const Text('🐢', style: TextStyle(fontSize: 20)),
                    Expanded(
                      child: Slider(
                        value: a11y.ttsSpeed,
                        min: AppConstants.minTtsSpeed,
                        max: AppConstants.maxTtsSpeed,
                        divisions: 12,
                        label: '${a11y.ttsSpeed.toStringAsFixed(1)}x',
                        onChanged: (v) => notifier.setTtsSpeed(v),
                      ),
                    ),
                    const Text('🐇', style: TextStyle(fontSize: 20)),
                  ],
                ),
                Center(
                  child: Text(
                    '${a11y.ttsSpeed.toStringAsFixed(1)}x speed',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ── High Contrast ──
                _sectionTitle('Contrast'),
                _toggleRow(
                  'High Contrast Mode',
                  'Uses pure black text on white background',
                  a11y.highContrast,
                  () => notifier.toggleHighContrast(),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _toggleRow(
    String title,
    String subtitle,
    bool value,
    VoidCallback onToggle,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSoft,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (_) => onToggle(),
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _colorOption(
    String label,
    Color color,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            if (!selected) const SizedBox(height: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
