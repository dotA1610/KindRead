import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../child/providers/child_provider.dart';
import '../../../services/lesson_service.dart';

/// Writing Exercises page — writing prompt, text area, feedback, more exercises.
class WritingScreen extends ConsumerStatefulWidget {
  const WritingScreen({super.key});

  @override
  ConsumerState<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends ConsumerState<WritingScreen> {
  final _controller = TextEditingController(
    text:
        'My favourite animal is a dolphin. Dolphins are very smart and friendly. They are also very fast and playful in the ocean.',
  );
  bool _submitted = false;

  int get _wordCount {
    final text = _controller.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(childProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          _buildSidebar(context),
          Expanded(
            child: Column(
              children: [
                _buildTopNav(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          children: [
                            Text('✏️', style: TextStyle(fontSize: 32)),
                            const SizedBox(width: 12),
                            Text(
                              'Writing',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Exercises',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 400.ms),
                        const SizedBox(height: 6),
                        Text(
                          'Practice writing with helpful tools to support you.',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSoft,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Keep Writing banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 22),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFFB347),
                                Color(0xFFFFC970),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(
                                AppConstants.borderRadiusLarge),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Keep Writing! ✏️',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'You\'ve written ${child.totalWordsWritten} words so far. Every word counts!',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 100.ms, duration: 400.ms)
                            .slideY(begin: 0.05),
                        const SizedBox(height: 28),

                        // Today's Writing Prompt
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.secondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('✏️', style: TextStyle(fontSize: 16)),
                                  const SizedBox(width: 8),
                                  Text(
                                    "TODAY'S WRITING PROMPT",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondary,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Write about your favourite animal and why you like it. Try to use at least 3 describing words!',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                        const SizedBox(height: 20),

                        // Writing area
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 160),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: TextField(
                            controller: _controller,
                            maxLines: null,
                            minLines: 5,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              fontSize: 17,
                              color: AppColors.textDark,
                              height: 1.6,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Start writing here...',
                              hintStyle: TextStyle(
                                color: AppColors.textHint,
                                fontSize: 17,
                              ),
                              fillColor: Colors.transparent,
                              filled: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
                        const SizedBox(height: 16),

                        // Action buttons + word count
                        Row(
                          children: [
                            _actionButton(
                              icon: Icons.mic_rounded,
                              label: 'Voice Input',
                              outlined: true,
                            ),
                            const SizedBox(width: 12),
                            _actionButton(
                              icon: Icons.volume_up_rounded,
                              label: 'Read Back',
                              outlined: true,
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: () async {
                                final text = _controller.text.trim();
                                if (text.isEmpty) return;

                                setState(() => _submitted = true);

                                // Give XP based on words
                                final xp = _wordCount * 2;
                                final newAchievements =
                                    await LessonService.completeLesson(
                                  childId: child.id,
                                  lessonId:
                                      'writing-${DateTime.now().millisecondsSinceEpoch}',
                                  lessonType: 'writing',
                                  lessonTitle: 'Writing Practice',
                                  starsEarned: 3,
                                  xpEarned: xp,
                                  answers: [],
                                  writingSubmission: text,
                                  wordsWritten: _wordCount,
                                );

                                if (mounted) {
                                  // ignore: use_build_context_synchronously
                                  context.push('/child/reward', extra: {
                                    'xp': xp,
                                    'stars': 3,
                                    'achievements': newAchievements,
                                  });
                                }
                              },
                              icon: Icon(Icons.check_rounded, size: 18),
                              label: Text('Submit ✓'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.secondary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$_wordCount words',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textSoft,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
                        const SizedBox(height: 16),

                        // Feedback banner
                        if (_submitted || _wordCount > 10)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.greenLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.green.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text('✅', style: TextStyle(fontSize: 16)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Great spelling! Try adding more describing words to make your writing even better.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                              .animate()
                              .fadeIn(duration: 300.ms)
                              .slideY(begin: 0.1),
                        const SizedBox(height: 32),

                        // More Writing Exercises
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'More Writing Exercises',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: Text(
                                'See all',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _exerciseCard(
                                emoji: '📝',
                                title: 'Finish the Story',
                                description:
                                    'Read the beginning of a story and write your own ending.',
                                difficulty: 'Easy',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _exerciseCard(
                                emoji: '💌',
                                title: 'Write a Letter',
                                description:
                                    'Write a friendly letter to a character from a story you read.',
                                difficulty: 'Medium',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _exerciseCard(
                                emoji: '🌟',
                                title: 'Describe Your Day',
                                description:
                                    'Write about something fun you did today or yesterday.',
                                difficulty: 'Easy',
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

                        const SizedBox(height: 40),
                      ],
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

  Widget _actionButton({
    required IconData icon,
    required String label,
    bool outlined = false,
  }) {
    return OutlinedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textDark,
        side: BorderSide(color: AppColors.divider),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _exerciseCard({
    required String emoji,
    required String title,
    required String description,
    required String difficulty,
  }) {
    final diffColor = {
          'Easy': AppColors.green,
          'Medium': AppColors.secondary,
          'Hard': AppColors.red,
        }[difficulty] ??
        AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: TextStyle(fontSize: 28)),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSoft,
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: diffColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              difficulty,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Sidebar ──
  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: AppConstants.sidebarWidth,
      color: AppColors.sidebarBg,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Text(
                  'kindread',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          _section('LEARN'),
          _sidebarItem(context, Icons.home_rounded, 'Home', false,
              () => context.go('/child')),
          _sidebarItem(context, Icons.menu_book_rounded, 'Reading', false,
              () => context.go('/child/reading'),
              badge: 3),
          _sidebarItem(context, Icons.edit_rounded, 'Writing', true, () {}),
          _sidebarItem(context, Icons.abc_rounded, 'Phonics', false,
              () => context.go('/child/phonics')),
          _sidebarItem(context, Icons.headphones_rounded, 'Listen & Learn',
              false, () => context.go('/child/listen')),
          const SizedBox(height: 16),
          _section('MY JOURNEY'),
          _sidebarItem(context, Icons.emoji_events_rounded, 'Achievements',
              false, () => context.go('/child/achievements')),
          _sidebarItem(context, Icons.trending_up_rounded, 'My Progress', false,
              () => context.go('/child/progress')),
          _sidebarItem(context, Icons.local_fire_department_rounded, 'Streak',
              false, () => context.go('/child/streak')),
          const SizedBox(height: 16),
          _section('SUPPORT'),
          _sidebarItem(context, Icons.accessibility_new_rounded,
              'Accessibility', false, () => context.go('/accessibility')),
          _sidebarItem(context, Icons.person_rounded, 'Parent View', false,
              () => context.go('/parent')),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.sidebarText.withValues(alpha: 0.5),
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _sidebarItem(BuildContext context, IconData icon, String label,
      bool active, VoidCallback onTap,
      {int? badge}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: active
                ? AppColors.sidebarActive.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: 20,
                  color: active ? AppColors.primary : AppColors.sidebarText),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.primary : AppColors.sidebarText,
                ),
              ),
              if (badge != null) ...[
                const Spacer(),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$badge',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Top Nav ──
  Widget _buildTopNav(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.divider.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          const Spacer(),
          _topNavItem('Dashboard', false, () => context.go('/child')),
          _topNavItem('Lessons', true, () {}),
          _topNavItem('Progress', false, () {}),
          _topNavItem('Settings', false, () {}),
          const SizedBox(width: 16),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.secondaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text('🧒', style: TextStyle(fontSize: 20)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topNavItem(String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.textDark : AppColors.textSoft,
          ),
        ),
      ),
    );
  }
}
