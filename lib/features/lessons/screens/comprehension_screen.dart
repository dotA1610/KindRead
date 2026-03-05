import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../models/lesson.dart';
import '../../../data/sample_lessons.dart';
import '../../child/providers/child_provider.dart';
import '../../../services/lesson_service.dart';

/// Comprehension screen — 3 MCQs after each reading lesson.
class ComprehensionScreen extends ConsumerStatefulWidget {
  final String lessonId;
  const ComprehensionScreen({super.key, required this.lessonId});

  @override
  ConsumerState<ComprehensionScreen> createState() =>
      _ComprehensionScreenState();
}

class _ComprehensionScreenState extends ConsumerState<ComprehensionScreen> {
  late Lesson _lesson;
  int _currentQuestion = 0;
  int? _selectedAnswer;
  bool _answered = false;
  int _correctCount = 0;

  @override
  void initState() {
    super.initState();
    _lesson = sampleLessons.firstWhere(
      (l) => l.id == widget.lessonId,
      orElse: () => sampleLessons[0],
    );
  }

  Question get _question => _lesson.questions[_currentQuestion];
  bool get _isLastQuestion => _currentQuestion >= _lesson.questions.length - 1;

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == _question.correctIndex) _correctCount++;
    });
  }

  Future<void> _nextQuestion() async {
    if (_isLastQuestion) {
      // Calculate stars: 3 = all correct, 2 = most, 1 = some
      final stars = _correctCount == _lesson.questions.length
          ? 3
          : _correctCount >= (_lesson.questions.length / 2).ceil()
              ? 2
              : 1;

      final child = ref.read(childProvider);
      final newAchievements = await LessonService.completeLesson(
        childId: child.id,
        lessonId: _lesson.id,
        lessonType: 'reading',
        lessonTitle: _lesson.title,
        starsEarned: stars,
        xpEarned: stars * 20,
        answers: [],
      );

      if (mounted) {
        context.go(
          '/child/reward',
          extra: {
            'xp': stars * 20,
            'stars': stars,
            'achievements': newAchievements,
          },
        );
      }
      return;
    }
    setState(() {
      _currentQuestion++;
      _selectedAnswer = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/child/lesson/${_lesson.id}'),
        ),
        title: Text('${_lesson.title} — Questions'),
      ),
      body: Column(
        children: [
          // Progress
          LinearProgressIndicator(
            value: (_currentQuestion + 1) / _lesson.questions.length,
            backgroundColor: AppColors.divider.withValues(alpha: 0.3),
            color: AppColors.primary,
            minHeight: 4,
          ),

          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Question number
                      Text(
                        'Question ${_currentQuestion + 1} of ${_lesson.questions.length}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSoft,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Question text
                      Text(
                        _question.question,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          height: 1.4,
                        ),
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),
                      const SizedBox(height: 36),

                      // Options
                      ...List.generate(_question.options.length, (i) {
                        final isSelected = _selectedAnswer == i;
                        final isCorrect = i == _question.correctIndex;
                        Color bgColor = AppColors.white;
                        Color borderColor = AppColors.divider;
                        Color textColor = AppColors.textDark;

                        if (_answered) {
                          if (isCorrect) {
                            bgColor = AppColors.greenLight;
                            borderColor = AppColors.green;
                            textColor = AppColors.green;
                          } else if (isSelected && !isCorrect) {
                            bgColor = AppColors.redLight;
                            borderColor = AppColors.red;
                            textColor = AppColors.red;
                          }
                        } else if (isSelected) {
                          bgColor = AppColors.primaryLight;
                          borderColor = AppColors.primary;
                          textColor = AppColors.primary;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _selectAnswer(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 18,
                              ),
                              decoration: BoxDecoration(
                                color: bgColor,
                                border: Border.all(
                                  color: borderColor,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.borderRadius,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected || (_answered && isCorrect)
                                              ? borderColor
                                              : AppColors.divider.withValues(
                                                  alpha: 0.3,
                                                ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(
                                          65 + i,
                                        ), // A, B, C, D
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: isSelected ||
                                                  (_answered && isCorrect)
                                              ? AppColors.white
                                              : AppColors.textSoft,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      _question.options[i],
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                  if (_answered && isCorrect)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.green,
                                      size: 24,
                                    ),
                                  if (_answered && isSelected && !isCorrect)
                                    const Icon(
                                      Icons.cancel_rounded,
                                      color: AppColors.red,
                                      size: 24,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 24),

                      // Feedback + Next
                      if (_answered)
                        Column(
                          children: [
                            Text(
                              _selectedAnswer == _question.correctIndex
                                  ? '🎉 Great job! That\'s correct!'
                                  : '💪 Nice try! The answer is highlighted.',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _selectedAnswer == _question.correctIndex
                                    ? AppColors.green
                                    : AppColors.secondary,
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 300.ms)
                                .scale(begin: const Offset(0.95, 0.95)),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _nextQuestion,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 16,
                                ),
                              ),
                              child: Text(
                                _isLastQuestion ? 'See Results 🌟' : 'Next →',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
