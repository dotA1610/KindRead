import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/kindread_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/child_provider.dart';
import '../models/child_profile.dart';
import '../../../data/sample_lessons.dart';

/// Child Dashboard — matches the UI mockup.
/// Greeting, XP bar, stats, Today's Lesson, Recent Lessons, My Progress.
class ChildDashboardScreen extends ConsumerWidget {
  const ChildDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(childProvider);
    final todayLesson = sampleLessons[0]; // The Brave Little Turtle

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // ── Sidebar ──
          _buildSidebar(context),

          // ── Main content ──
          Expanded(
            child: Column(
              children: [
                // Top nav bar
                _buildTopNav(context),
                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Greeting
                        Text(
                          'Good morning, ${child.name} 👋',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ).animate().fadeIn(duration: 500.ms),
                        const SizedBox(height: 4),
                        Text(
                          'You\'re on a ${child.streakDays}-day streak! Keep it going today.',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textSoft,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // XP Progress Bar
                        XpProgressBar(
                          currentXp: child.xp,
                          xpForNextLevel: child.xpForNextLevel,
                          level: child.level,
                        ).animate().fadeIn(delay: 100.ms, duration: 500.ms),
                        const SizedBox(height: 24),

                        // Stat cards row
                        Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                emoji: '📘',
                                label: 'Lessons Done',
                                value: '${child.lessonsCompleted}',
                                backgroundColor: AppColors.primaryLight,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: StatCard(
                                emoji: '🔥',
                                label: 'Day Streak',
                                value: '${child.streakDays}',
                                backgroundColor: AppColors.secondaryLight,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: StatCard(
                                emoji: '⭐',
                                label: 'Stars Earned',
                                value: '${child.starsEarned}',
                                backgroundColor: AppColors.greenLight,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 200.ms, duration: 500.ms),
                        const SizedBox(height: 24),

                        // Today's Lesson card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF4A8FE7),
                                Color(0xFF6BA8F7),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(
                              AppConstants.borderRadiusLarge,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.25,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          8,
                                        ),
                                      ),
                                      child: const Text(
                                        "TODAY'S LESSON",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '${todayLesson.title} ${todayLesson.emoji ?? ""}',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      children: [
                                        _lessonChip(
                                          '📖 Reading',
                                          Colors.white.withValues(
                                            alpha: 0.2,
                                          ),
                                        ),
                                        _lessonChip(
                                          '⏱ ${todayLesson.durationMinutes} mins',
                                          Colors.white.withValues(
                                            alpha: 0.2,
                                          ),
                                        ),
                                        _lessonChip(
                                          '⭐ Easy',
                                          Colors.white.withValues(
                                            alpha: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => context.go(
                                  '/child/lesson/${todayLesson.id}',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.white,
                                  foregroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Start Lesson',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 300.ms, duration: 500.ms)
                            .slideY(begin: 0.05),
                        const SizedBox(height: 28),

                        // Recent Lessons + My Progress
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Recent Lessons
                            Expanded(flex: 3, child: _buildRecentLessons()),
                            const SizedBox(width: 24),
                            // My Progress
                            Expanded(
                                flex: 2, child: _buildProgressSection(child)),
                          ],
                        ).animate().fadeIn(delay: 400.ms, duration: 500.ms),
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

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: AppConstants.sidebarWidth,
      color: AppColors.sidebarBg,
      child: Column(
        children: [
          // Logo
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Text(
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

          // Nav sections
          _sidebarSection('LEARN'),
          _sidebarItem(Icons.home_rounded, 'Home', true, () {}),
          _sidebarItem(
            Icons.menu_book_rounded,
            'Reading',
            false,
            () => context.go('/child/reading'),
            badge: 3,
          ),
          _sidebarItem(Icons.edit_rounded, 'Writing', false,
              () => context.go('/child/writing')),
          _sidebarItem(Icons.abc_rounded, 'Phonics', false,
              () => context.go('/child/phonics')),
          _sidebarItem(
            Icons.headphones_rounded,
            'Listen & Learn',
            false,
            () => context.go('/child/listen'),
          ),

          const SizedBox(height: 16),
          _sidebarSection('MY JOURNEY'),
          _sidebarItem(
            Icons.emoji_events_rounded,
            'Achievements',
            false,
            () => context.go('/child/achievements'),
          ),
          _sidebarItem(Icons.trending_up_rounded, 'My Progress', false,
              () => context.go('/child/progress')),
          _sidebarItem(
            Icons.local_fire_department_rounded,
            'Streak',
            false,
            () => context.go('/child/streak'),
          ),

          const SizedBox(height: 16),
          _sidebarSection('SUPPORT'),
          _sidebarItem(
            Icons.accessibility_new_rounded,
            'Accessibility',
            false,
            () => context.go('/accessibility'),
          ),
          _sidebarItem(
            Icons.person_rounded,
            'Parent View',
            false,
            () => context.go('/parent'),
          ),

          const Spacer(),
        ],
      ),
    );
  }

  Widget _sidebarSection(String title) {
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

  Widget _sidebarItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap, {
    int? badge,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.sidebarActive.withValues(alpha: 0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isActive ? AppColors.primary : AppColors.sidebarText,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.primary : AppColors.sidebarText,
                ),
              ),
              if (badge != null) ...[
                const Spacer(),
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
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
          _topNavItem('Dashboard', true),
          _topNavItem('Lessons', false),
          _topNavItem('Progress', false),
          _topNavItem('Settings', false),
          const SizedBox(width: 16),
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.secondaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text('🧒', style: TextStyle(fontSize: 20)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topNavItem(String label, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? AppColors.textDark : AppColors.textSoft,
        ),
      ),
    );
  }

  Widget _lessonChip(String label, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildRecentLessons() {
    return KindreadCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Lessons',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('See all')),
            ],
          ),
          const SizedBox(height: 12),
          ...sampleRecentLessons.map((l) => _recentLessonTile(l)),
        ],
      ),
    );
  }

  Widget _recentLessonTile(RecentLessonData lesson) {
    final iconMap = {
      'Reading': Icons.menu_book_rounded,
      'Writing': Icons.edit_rounded,
      'Listening': Icons.headphones_rounded,
      'Phonics': Icons.abc_rounded,
    };
    final colorMap = {
      'Reading': AppColors.primary,
      'Writing': AppColors.red,
      'Listening': AppColors.secondary,
      'Phonics': AppColors.green,
    };
    final statusColors = {
      'done': AppColors.green,
      'in_progress': AppColors.secondary,
      'new': AppColors.primary,
    };
    final statusLabels = {
      'done': 'Done ✓',
      'in_progress': 'In Progress',
      'new': 'New',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (colorMap[lesson.type] ?? AppColors.primary).withValues(
                alpha: 0.1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              iconMap[lesson.type] ?? Icons.book,
              color: colorMap[lesson.type] ?? AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lesson.type} · ${lesson.subtype}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lesson.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (statusColors[lesson.status] ?? AppColors.primary)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusLabels[lesson.status] ?? lesson.status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: statusColors[lesson.status] ?? AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(ChildProfile child) {
    return KindreadCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Progress',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('Details')),
            ],
          ),
          _progressItem(
              '📖 Reading',
              (child.readingLessonsCompleted / 20.0).clamp(0.0, 1.0),
              AppColors.primary),
          const SizedBox(height: 14),
          _progressItem(
              '✏️ Writing',
              (child.writingLessonsCompleted / 20.0).clamp(0.0, 1.0),
              AppColors.secondary),
          const SizedBox(height: 14),
          _progressItem(
              '🔤 Phonics',
              (child.phonicsLessonsCompleted / 20.0).clamp(0.0, 1.0),
              AppColors.green),
          const SizedBox(height: 14),
          _progressItem(
              '🎧 Listening',
              (child.listeningLessonsCompleted / 20.0).clamp(0.0, 1.0),
              AppColors.primary),
        ],
      ),
    );
  }

  Widget _progressItem(String label, double progress, Color color) {
    return KindreadProgressBar(
      progress: progress,
      color: color,
      label: label,
      showPercentage: true,
      height: 8,
    );
  }
}
