import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../core/theme/app_colors.dart';
import '../../accessibility/providers/accessibility_provider.dart';
import '../models/lesson.dart';
import '../../../data/sample_lessons.dart';

/// Reading lesson screen — TTS + word-by-word highlighting.
class ReadingScreen extends ConsumerStatefulWidget {
  final String lessonId;
  const ReadingScreen({super.key, required this.lessonId});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  late FlutterTts _tts;
  late Lesson _lesson;
  int _currentWordIndex = -1;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _lesson = sampleLessons.firstWhere(
      (l) => l.id == widget.lessonId,
      orElse: () => sampleLessons[0],
    );
    _initTts();
  }

  Future<void> _initTts() async {
    _tts = FlutterTts();
    await _tts.setLanguage('en-US');
    final a11y = ref.read(accessibilityProvider);
    await _tts.setSpeechRate(a11y.ttsSpeed);
    await _tts.setPitch(1.0);

    _tts.setProgressHandler((
      String text,
      int startOffset,
      int endOffset,
      String word,
    ) {
      // Find the word index matching the spoken word
      for (int i = _currentWordIndex + 1;
          i < _lesson.passageWords.length;
          i++) {
        final cleaned = _lesson.passageWords[i]
            .replaceAll(RegExp(r'[^\w\s]'), '')
            .toLowerCase();
        if (cleaned == word.toLowerCase() ||
            _lesson.passageWords[i].toLowerCase().contains(
                  word.toLowerCase(),
                )) {
          if (mounted) setState(() => _currentWordIndex = i);
          break;
        }
      }
    });

    _tts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentWordIndex = -1;
        });
      }
    });

    // TTS ready
  }

  Future<void> _play() async {
    if (_isPlaying) {
      await _tts.stop();
      setState(() {
        _isPlaying = false;
        _currentWordIndex = -1;
      });
      return;
    }

    final a11y = ref.read(accessibilityProvider);
    await _tts.setSpeechRate(a11y.ttsSpeed);
    setState(() {
      _isPlaying = true;
      _currentWordIndex = 0;
    });

    // Read word by word for highlighting
    for (int i = 0; i < _lesson.passageWords.length; i++) {
      if (!_isPlaying || !mounted) break;
      setState(() => _currentWordIndex = i);
      await _tts.speak(_lesson.passageWords[i]);
      await _tts.awaitSpeakCompletion(true);
      // Small pause between words
      await Future.delayed(const Duration(milliseconds: 80));
    }

    if (mounted) {
      setState(() {
        _isPlaying = false;
        _currentWordIndex = -1;
      });
    }
  }

  Future<void> _speakWord(String word) async {
    await _tts.stop();
    await _tts.speak(word);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = ref.watch(accessibilityProvider);
    final bgColor =
        AppColors.accessibilityBackgrounds[a11y.bgColor] ?? AppColors.bgCream;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/child'),
        ),
        title: Text(_lesson.title),
        actions: [
          // Accessibility quick toggle
          IconButton(
            icon: const Icon(Icons.accessibility_new_rounded),
            onPressed: () => context.push('/accessibility'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          LinearProgressIndicator(
            value: 0.5,
            backgroundColor: AppColors.divider.withValues(alpha: 0.3),
            color: AppColors.primary,
            minHeight: 4,
          ),

          // Passage area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Wrap(
                    spacing: a11y.wordSpacing,
                    runSpacing: a11y.lineHeight * 10,
                    children: List.generate(
                      _lesson.passageWords.length,
                      (i) => _buildWord(i, a11y),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Bottom controls
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border(
                top: BorderSide(
                  color: AppColors.divider.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // TTS Speed
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${a11y.ttsSpeed.toStringAsFixed(1)}x',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.remove_rounded),
                  onPressed: () {
                    final newSpeed = (a11y.ttsSpeed - 0.1).clamp(0.2, 0.8);
                    ref
                        .read(accessibilityProvider.notifier)
                        .setTtsSpeed(newSpeed);
                  },
                ),
                const SizedBox(width: 8),

                // Play/Pause
                GestureDetector(
                  onTap: _play,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isPlaying
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                ),

                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () {
                    final newSpeed = (a11y.ttsSpeed + 0.1).clamp(0.2, 0.8);
                    ref
                        .read(accessibilityProvider.notifier)
                        .setTtsSpeed(newSpeed);
                  },
                ),
                const SizedBox(width: 24),

                // Continue to Questions
                ElevatedButton.icon(
                  onPressed: () =>
                      context.go('/child/lesson/${_lesson.id}/questions'),
                  icon: const Icon(Icons.quiz_rounded, size: 20),
                  label: const Text('Answer Questions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWord(int index, accessibility) {
    final word = _lesson.passageWords[index];
    final isHighlighted = index == _currentWordIndex;
    final isPast = _currentWordIndex > 0 && index < _currentWordIndex;

    return GestureDetector(
      onTap: () => _speakWord(word),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          color: isHighlighted ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          word,
          style: TextStyle(
            fontFamily: accessibility.dyslexicFont ? 'OpenDyslexic' : null,
            fontSize: accessibility.fontSize,
            fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.w400,
            color: isPast
                ? AppColors.textSoft
                : isHighlighted
                    ? AppColors.primary
                    : AppColors.textDark,
            letterSpacing: accessibility.letterSpacing,
            height: accessibility.lineHeight,
          ),
        ),
      ),
    );
  }
}
