import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/child_provider.dart';

/// My Progress — stats, weekly activity chart, subject progress bars.
class MyProgressScreen extends ConsumerWidget {
  const MyProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(childProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          _Sidebar(active: 'My Progress'),
          Expanded(
            child: Column(
              children: [
                _topNav(context),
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
                            Text('📊', style: TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Text('My Progress',
                                style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary)),
                          ],
                        ).animate().fadeIn(duration: 400.ms),
                        const SizedBox(height: 6),
                        Text(
                          'See how much you\'ve grown — you\'re doing great!',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textSoft),
                        ),
                        const SizedBox(height: 24),

                        // Great Progress banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              Color(0xFFFFB347),
                              Color(0xFFFFC970),
                            ]),
                            borderRadius: BorderRadius.circular(
                                AppConstants.borderRadiusLarge),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Great Progress, ${child.name}! 🎉',
                                        style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white)),
                                    const SizedBox(height: 6),
                                    Text(
                                      'You\'ve improved across all subjects this month.',
                                      style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('Level ${child.level}',
                                      style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white)),
                                  Text(
                                      '${child.xp} / ${child.xpForNextLevel} XP',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 100.ms, duration: 400.ms)
                            .slideY(begin: 0.05),
                        const SizedBox(height: 24),

                        // Stats row
                        Row(
                          children: [
                            _statCard('${child.lessonsCompleted}', 'Lessons',
                                AppColors.primary),
                            const SizedBox(width: 16),
                            _statCard('${child.starsEarned}', 'Stars',
                                AppColors.secondary),
                            const SizedBox(width: 16),
                            _statCard('${child.xp}', 'XP', AppColors.green),
                            const SizedBox(width: 16),
                            _statCard(
                                '${child.streakDays}', 'Streak', AppColors.red),
                          ],
                        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                        const SizedBox(height: 24),

                        // This Week's Activity
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color:
                                    AppColors.divider.withValues(alpha: 0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("This Week's Activity",
                                      style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark)),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                        color: AppColors.greenLight,
                                        borderRadius: BorderRadius.circular(8)),
                                    child: Text('7 days',
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.green)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 140,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    _bar('Mon', 0.55, AppColors.primary),
                                    _bar('Tue', 0.7, AppColors.primary),
                                    _bar('Wed', 0.5, AppColors.primary),
                                    _bar('Thu', 0.85, AppColors.primary),
                                    _bar('Fri', 0.6, AppColors.primary),
                                    _bar('Sat', 0.4, AppColors.secondary),
                                    _bar('Sun', 0.9, AppColors.green),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 250.ms, duration: 400.ms),
                        const SizedBox(height: 24),

                        // Subject progress cards
                        _subjectProgress(
                          icon: '📖',
                          title: 'Reading',
                          percent: ((child.readingLessonsCompleted / 20.0)
                                      .clamp(0.0, 1.0) *
                                  100)
                              .toInt(),
                          color: AppColors.primary,
                          stats:
                              '${child.readingLessonsCompleted} lessons done',
                          stars: 3,
                        ),
                        const SizedBox(height: 16),
                        _subjectProgress(
                          icon: '✏️',
                          title: 'Writing',
                          percent: ((child.writingLessonsCompleted / 20.0)
                                      .clamp(0.0, 1.0) *
                                  100)
                              .toInt(),
                          color: AppColors.secondary,
                          stats:
                              '${child.writingLessonsCompleted} exercises done',
                          stars: 2,
                        ),
                        const SizedBox(height: 16),
                        _subjectProgress(
                          icon: '🔤',
                          title: 'Phonics',
                          percent: ((child.phonicsLessonsCompleted / 20.0)
                                      .clamp(0.0, 1.0) *
                                  100)
                              .toInt(),
                          color: AppColors.green,
                          stats:
                              '${child.phonicsLessonsCompleted} lessons done',
                          stars: 3,
                        ),
                        const SizedBox(height: 16),
                        _subjectProgress(
                          icon: '🎧',
                          title: 'Listening',
                          percent: ((child.listeningLessonsCompleted / 20.0)
                                      .clamp(0.0, 1.0) *
                                  100)
                              .toInt(),
                          color: Color(0xFFE91E63),
                          stats:
                              '${child.listeningLessonsCompleted} stories listened',
                          stars: 3,
                        ),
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

  Widget _statCard(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _bar(String day, double height, Color color) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 600),
              height: 100 * height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 8),
            Text(day,
                style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _subjectProgress({
    required String icon,
    required String title,
    required int percent,
    required Color color,
    required String stats,
    required int stars,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10)),
                child:
                    Center(child: Text(icon, style: TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 12),
              Text(title,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
              const Spacer(),
              Text('$percent%',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent / 100,
              backgroundColor: color.withValues(alpha: 0.12),
              color: color,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(stats,
                  style: TextStyle(fontSize: 13, color: AppColors.textSoft)),
              const SizedBox(width: 12),
              Text('Best: $stars stars',
                  style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSoft,
                      fontWeight: FontWeight.w500)),
              const SizedBox(width: 4),
              ...List.generate(
                  stars,
                  (i) => Icon(Icons.star_rounded,
                      size: 16, color: AppColors.secondary)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 300), duration: 400.ms);
  }

  Widget _topNav(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
            bottom:
                BorderSide(color: AppColors.divider.withValues(alpha: 0.5))),
      ),
      child: Row(children: [
        const Spacer(),
        _topNavItem(context, 'Dashboard', false, () => context.go('/child')),
        _topNavItem(context, 'Lessons', false, () {}),
        _topNavItem(context, 'Progress', true, () {}),
        _topNavItem(context, 'Settings', false, () {}),
        const SizedBox(width: 16),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              color: AppColors.secondaryLight,
              borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text('🧒', style: TextStyle(fontSize: 20))),
        ),
      ]),
    );
  }

  Widget _topNavItem(
      BuildContext ctx, String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
          onTap: onTap,
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.textDark : AppColors.textSoft))),
    );
  }
}

// ── Reused sidebar ──
class _Sidebar extends StatelessWidget {
  final String active;
  const _Sidebar({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppConstants.sidebarWidth,
      color: AppColors.sidebarBg,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text('kindread',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5)),
        ),
        _sec('LEARN'),
        _nav(context, Icons.home_rounded, 'Home', () => context.go('/child')),
        _nav(context, Icons.menu_book_rounded, 'Reading',
            () => context.go('/child/reading'),
            badge: 3),
        _nav(context, Icons.edit_rounded, 'Writing',
            () => context.go('/child/writing')),
        _nav(context, Icons.abc_rounded, 'Phonics',
            () => context.go('/child/phonics')),
        _nav(context, Icons.headphones_rounded, 'Listen & Learn',
            () => context.go('/child/listen')),
        const SizedBox(height: 16),
        _sec('MY JOURNEY'),
        _nav(context, Icons.emoji_events_rounded, 'Achievements',
            () => context.go('/child/achievements')),
        _nav(context, Icons.trending_up_rounded, 'My Progress',
            () => context.go('/child/progress')),
        _nav(context, Icons.local_fire_department_rounded, 'Streak',
            () => context.go('/child/streak')),
        const SizedBox(height: 16),
        _sec('SUPPORT'),
        _nav(context, Icons.accessibility_new_rounded, 'Accessibility',
            () => context.go('/accessibility')),
        _nav(context, Icons.person_rounded, 'Parent View',
            () => context.go('/parent')),
        const Spacer(),
      ]),
    );
  }

  Widget _sec(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Text(t,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.sidebarText.withValues(alpha: 0.5),
              letterSpacing: 1)));

  Widget _nav(BuildContext ctx, IconData icon, String label, VoidCallback onTap,
      {int? badge}) {
    final isActive = label == active;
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
          child: Row(children: [
            Icon(icon,
                size: 20,
                color: isActive ? AppColors.primary : AppColors.sidebarText),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color:
                        isActive ? AppColors.primary : AppColors.sidebarText)),
            if (badge != null) ...[
              const Spacer(),
              Container(
                width: 22,
                height: 22,
                decoration:
                    BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                child: Center(
                    child: Text('$badge',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white))),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
