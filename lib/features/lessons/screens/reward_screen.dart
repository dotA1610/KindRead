import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';

/// Reward / Completion screen — stars earned, XP animation, encouraging message.
class RewardScreen extends ConsumerStatefulWidget {
  final int xp;
  final int stars;
  final List<String> achievements;

  const RewardScreen({
    super.key,
    required this.xp,
    required this.stars,
    this.achievements = const [],
  });

  @override
  ConsumerState<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends ConsumerState<RewardScreen> {
  // We no longer award XP/Stars here since LessonService.completeLesson handles it natively in Firestore!

  String get _message {
    if (widget.stars == 3) return 'Amazing! Perfect score! 🌟';
    if (widget.stars == 2) return 'Great work! Keep it up! 💪';
    return 'Good effort! You\'re learning! 🌱';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Stars
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final earned = i < widget.stars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      earned ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: earned ? AppColors.secondary : AppColors.divider,
                      size: 72,
                    )
                        .animate(
                          delay: Duration(milliseconds: 200 + (i * 300)),
                        )
                        .fadeIn(duration: 400.ms)
                        .scale(
                          begin: const Offset(0.3, 0.3),
                          curve: Curves.elasticOut,
                          duration: 800.ms,
                        ),
                  );
                }),
              ),
              const SizedBox(height: 32),

              // Message
              Text(
                _message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ).animate(delay: 1000.ms).fadeIn(duration: 600.ms),

              if (widget.achievements.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Unlocked ${widget.achievements.length} Achievement(s)! 🏆',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ).animate(delay: 1100.ms).fadeIn().slideY(begin: 0.2),
              ],

              const SizedBox(height: 28),

              // XP earned
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondaryLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('⚡', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 10),
                    Text(
                      '+${widget.xp} XP',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              )
                  .animate(delay: 1400.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.2),

              const SizedBox(height: 48),

              // Continue button
              ElevatedButton(
                onPressed: () => context.go('/child'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 18,
                  ),
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Continue →',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ).animate(delay: 1600.ms).fadeIn(duration: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
