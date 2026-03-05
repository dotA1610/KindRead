import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../child/providers/child_provider.dart';
import '../../../services/lesson_service.dart';

/// Reading Lessons page — browse and pick a story to read.
class ReadingLessonsScreen extends ConsumerWidget {
  const ReadingLessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(childProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // Reuse sidebar from dashboard
          const _ReadingSidebar(),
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
                            Text('📖', style: TextStyle(fontSize: 32)),
                            const SizedBox(width: 12),
                            const Text(
                              'Reading Lessons',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(duration: 400.ms),
                        const SizedBox(height: 6),
                        const Text(
                          'Choose a story to read or continue where you left off.',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSoft,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Keep Reading banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 22),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFB347), Color(0xFFFFC970)],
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
                                'Keep Reading! 🌟',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'You\'ve completed ${child.readingLessonsCompleted} reading lessons so far. You\'re doing amazing!',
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

                        // Lesson cards grid
                        StreamBuilder<List<Map<String, dynamic>>>(
                          stream: LessonService.getLessonQueueStream(child.id),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(40.0),
                                  child: CircularProgressIndicator(
                                      color: AppColors.primary),
                                ),
                              );
                            }

                            final allLessons = snapshot.data!;
                            final readingLessons = allLessons
                                .where((l) => l['type'] == 'reading')
                                .toList();

                            if (readingLessons.isEmpty) {
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(40),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.divider),
                                ),
                                child: Column(
                                  children: [
                                    Text('🎉', style: TextStyle(fontSize: 48)),
                                    const SizedBox(height: 16),
                                    Text('All Caught Up!',
                                        style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textDark)),
                                    const SizedBox(height: 8),
                                    Text(
                                        'You have no reading lessons in your queue right now. Try another subject!',
                                        style: TextStyle(
                                            fontSize: 15,
                                            color: AppColors.textSoft)),
                                  ],
                                ),
                              );
                            }

                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final crossAxisCount =
                                    constraints.maxWidth > 900 ? 3 : 2;
                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 20,
                                    mainAxisSpacing: 20,
                                    childAspectRatio: 1.35,
                                  ),
                                  itemCount: readingLessons.length,
                                  itemBuilder: (context, index) {
                                    final lesson = readingLessons[index];
                                    return _LessonCard(
                                      lessonMap: lesson,
                                      isFirst: index == 0,
                                    )
                                        .animate()
                                        .fadeIn(
                                          delay: Duration(
                                              milliseconds: 200 + (index * 80)),
                                          duration: 400.ms,
                                        )
                                        .slideY(begin: 0.05);
                                  },
                                );
                              },
                            );
                          },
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

/// Sidebar with "Reading" active
class _ReadingSidebar extends StatelessWidget {
  const _ReadingSidebar();

  @override
  Widget build(BuildContext context) {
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
          _item(context, Icons.home_rounded, 'Home', false,
              () => context.go('/child')),
          _item(context, Icons.menu_book_rounded, 'Reading', true, () {},
              badge: 3),
          _item(context, Icons.edit_rounded, 'Writing', false,
              () => context.go('/child/writing')),
          _item(context, Icons.abc_rounded, 'Phonics', false,
              () => context.go('/child/phonics')),
          _item(context, Icons.headphones_rounded, 'Listen & Learn', false,
              () => context.go('/child/listen')),
          const SizedBox(height: 16),
          _section('MY JOURNEY'),
          _item(context, Icons.emoji_events_rounded, 'Achievements', false,
              () => context.go('/child/achievements')),
          _item(context, Icons.trending_up_rounded, 'My Progress', false,
              () => context.go('/child/progress')),
          _item(context, Icons.local_fire_department_rounded, 'Streak', false,
              () => context.go('/child/streak')),
          const SizedBox(height: 16),
          _section('SUPPORT'),
          _item(context, Icons.accessibility_new_rounded, 'Accessibility',
              false, () => context.go('/accessibility')),
          _item(context, Icons.person_rounded, 'Parent View', false,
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

  Widget _item(BuildContext context, IconData icon, String label, bool active,
      VoidCallback onTap,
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
}

/// Individual lesson card matching the mockup.
class _LessonCard extends StatelessWidget {
  final Map<String, dynamic> lessonMap;
  final bool isFirst;

  const _LessonCard({required this.lessonMap, this.isFirst = false});

  @override
  Widget build(BuildContext context) {
    final difficultyColors = {
      'easy': AppColors.green,
      'medium': AppColors.secondary,
      'hard': AppColors.red,
    };
    final diffStr =
        (lessonMap['difficulty'] as String? ?? 'easy').toLowerCase();
    final diffColor = difficultyColors[diffStr] ?? AppColors.primary;

    final content = lessonMap['content'] as Map<String, dynamic>? ?? {};
    final title = lessonMap['title'] ?? 'Reading Lesson';
    final desc = content['story'] as String? ?? 'A great story awaits!';
    final durationMins =
        (desc.length / 500).ceil().clamp(3, 15); // Rough reading time estimate
    final lessonId = lessonMap['id'] as String?;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(
          color: isFirst
              ? AppColors.secondary.withValues(alpha: 0.5)
              : AppColors.divider.withValues(alpha: 0.5),
          width: isFirst ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Emoji icon
          Text('📖', style: TextStyle(fontSize: 28)),
          const SizedBox(height: 10),

          // Difficulty + Duration badges
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: diffColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  diffStr.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$durationMins mins',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),

          // Description
          Expanded(
            child: Text(
              desc,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSoft,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Bottom row: stars + button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Stars (new lesson, so 0 earned)
              Row(
                children: List.generate(3, (i) {
                  return Icon(
                    Icons.star_outline_rounded,
                    color: AppColors.divider,
                    size: 22,
                  );
                }),
              ),
              // Button
              SizedBox(
                height: 36,
                child: ElevatedButton(
                  onPressed: () {
                    if (lessonId != null) {
                      context.go('/child/lesson/$lessonId');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isFirst ? AppColors.secondary : AppColors.primary,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(isFirst ? 'Start →' : 'Read'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
