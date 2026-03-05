import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../child/providers/child_provider.dart';
import '../../../services/lesson_service.dart';
import '../../../services/progress_service.dart';

/// Listen & Learn — audio player, recently played, more stories.
class ListenLearnScreen extends ConsumerStatefulWidget {
  const ListenLearnScreen({super.key});

  @override
  ConsumerState<ListenLearnScreen> createState() => _ListenLearnScreenState();
}

class _ListenLearnScreenState extends ConsumerState<ListenLearnScreen> {
  bool _isPlaying = true;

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
                            Text('🎧', style: TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Text('Listen & Learn',
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                )),
                          ],
                        ).animate().fadeIn(duration: 400.ms),
                        const SizedBox(height: 6),
                        Text(
                          'Listen to stories and audio lessons read aloud for you.',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textSoft),
                        ),
                        const SizedBox(height: 24),

                        // Storytime banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFFFB6C1),
                                Color(0xFFFFD1DC),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                                AppConstants.borderRadiusLarge),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Storytime! 🎭',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  )),
                              const SizedBox(height: 6),
                              Text(
                                'You\'ve listened to ${child.listeningLessonsCompleted} stories!',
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

                        // Audio Player + Recently Played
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
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Player side
                              Expanded(
                                flex: 3,
                                child:
                                    StreamBuilder<List<Map<String, dynamic>>>(
                                  stream: LessonService.getLessonQueueStream(
                                      child.id),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const Center(
                                          child: CircularProgressIndicator());
                                    }

                                    final listeningLessons = snapshot.data!
                                        .where((l) => l['type'] == 'listening')
                                        .toList();

                                    if (listeningLessons.isEmpty) {
                                      return Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(32.0),
                                          child: Text(
                                            'No audio stories available right now. Check back later!',
                                            style: TextStyle(
                                                fontSize: 18,
                                                color: AppColors.textSoft),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      );
                                    }

                                    final lesson = listeningLessons.first;

                                    return Column(
                                      children: [
                                        // Album art
                                        Container(
                                          height: 180,
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFFFE0E6),
                                                Color(0xFFFFCDD2)
                                              ],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(16),
                                          ),
                                          child: Center(
                                            child: Text('🦁',
                                                style: TextStyle(fontSize: 64)),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(lesson['title'] ?? 'Unknown Story',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textDark,
                                            )),
                                        const SizedBox(height: 4),
                                        Text(lesson['desc'] ?? 'Audio Lesson',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColors.green,
                                              fontWeight: FontWeight.w500,
                                            )),
                                        const SizedBox(height: 16),

                                        // Controls
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _controlBtn(Icons.replay_10_rounded,
                                                36, () {},
                                                color: AppColors.primary),
                                            const SizedBox(width: 16),
                                            GestureDetector(
                                              onTap: () => setState(() =>
                                                  _isPlaying = !_isPlaying),
                                              child: Container(
                                                width: 56,
                                                height: 56,
                                                decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xFFFF6B8A),
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                        color: const Color(
                                                                0xFFFF6B8A)
                                                            .withValues(
                                                                alpha: 0.3),
                                                        blurRadius: 12,
                                                        offset:
                                                            const Offset(0, 4)),
                                                  ],
                                                ),
                                                child: Icon(
                                                    _isPlaying
                                                        ? Icons.pause_rounded
                                                        : Icons
                                                            .play_arrow_rounded,
                                                    color: Colors.white,
                                                    size: 30),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            _controlBtn(
                                                Icons.forward_10_rounded,
                                                36,
                                                () {},
                                                color: AppColors.primary),
                                          ],
                                        ),
                                        const SizedBox(height: 24),
                                        ElevatedButton.icon(
                                          onPressed: () async {
                                            final newAchievements =
                                                await LessonService
                                                    .completeLesson(
                                              childId: child.id,
                                              lessonId: lesson['id'],
                                              lessonType: 'listening',
                                              lessonTitle: lesson['title'] ??
                                                  'Listening Practice',
                                              starsEarned: 3,
                                              xpEarned: 20,
                                              answers: [],
                                            );
                                            if (context.mounted) {
                                              context.push('/child/reward',
                                                  extra: {
                                                    'xp': 20,
                                                    'stars': 3,
                                                    'achievements':
                                                        newAchievements,
                                                  });
                                            }
                                          },
                                          icon: const Icon(
                                              Icons.check_circle_outline,
                                              size: 20),
                                          label: const Text('Mark as Done'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.green,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 24, vertical: 12),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12)),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 28),

                              // Recently Played
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Recently Played',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        )),
                                    const SizedBox(height: 16),
                                    StreamBuilder<List<Map<String, dynamic>>>(
                                      stream: ProgressService
                                          .getLessonHistoryStream(child.id,
                                              limit: 20),
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData) {
                                          return const CircularProgressIndicator();
                                        }

                                        final recentListening = snapshot.data!
                                            .where(
                                                (h) => h['type'] == 'listening')
                                            .take(3)
                                            .toList();

                                        if (recentListening.isEmpty) {
                                          return Text(
                                              "No stories completed yet.",
                                              style: TextStyle(
                                                  color: AppColors.textSoft));
                                        }

                                        return Column(
                                          children: recentListening.map((hist) {
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 12.0),
                                              child: _recentItem(
                                                  '📚',
                                                  'Story',
                                                  hist['title'] ?? 'Unknown',
                                                  'done'),
                                            );
                                          }).toList(),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                        const SizedBox(height: 28),

                        // More Stories
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('More Stories',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                )),
                            TextButton(
                              onPressed: () {},
                              child: Text('See all',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                                child: _storyCard('🐋', 'Ocean Mysteries',
                                    '15 mins', 'Hard', Color(0xFFE3F2FD))),
                            const SizedBox(width: 16),
                            Expanded(
                                child: _storyCard('🏔️', 'The Mountain Climber',
                                    '14 mins', 'Hard', Color(0xFFFFF9C4))),
                            const SizedBox(width: 16),
                            Expanded(
                                child: _storyCard('🦋', 'The Magic Butterfly',
                                    '7 mins', 'Easy', Color(0xFFE8F5E9))),
                          ],
                        ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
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

  Widget _controlBtn(IconData icon, double size, VoidCallback onTap,
      {Color? color}) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: size, color: color ?? AppColors.textSoft),
    );
  }

  Widget _recentItem(String emoji, String type, String title, String status) {
    final isDone = status == 'done';
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDone ? AppColors.greenLight : AppColors.secondaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Text(emoji, style: TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(type,
                  style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textHint,
                      fontWeight: FontWeight.w500)),
              Text(title,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark)),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isDone ? AppColors.green : AppColors.secondary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            isDone ? 'Done ✓' : 'In Progress',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _storyCard(String emoji, String title, String duration,
      String difficulty, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 80,
            width: double.infinity,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text(emoji, style: TextStyle(fontSize: 36))),
          ),
          const SizedBox(height: 12),
          Text(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark)),
          const SizedBox(height: 4),
          Text('$duration · $difficulty',
              style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSoft,
                  fontWeight: FontWeight.w500)),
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
            child: Text('kindread',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5)),
          ),
          _section('LEARN'),
          _nav(context, Icons.home_rounded, 'Home', false,
              () => context.go('/child')),
          _nav(context, Icons.menu_book_rounded, 'Reading', false,
              () => context.go('/child/reading'),
              badge: 3),
          _nav(context, Icons.edit_rounded, 'Writing', false,
              () => context.go('/child/writing')),
          _nav(context, Icons.abc_rounded, 'Phonics', false,
              () => context.go('/child/phonics')),
          _nav(
              context, Icons.headphones_rounded, 'Listen & Learn', true, () {}),
          const SizedBox(height: 16),
          _section('MY JOURNEY'),
          _nav(context, Icons.emoji_events_rounded, 'Achievements', false,
              () => context.go('/child/achievements')),
          _nav(context, Icons.trending_up_rounded, 'My Progress', false,
              () => context.go('/child/progress')),
          _nav(context, Icons.local_fire_department_rounded, 'Streak', false,
              () => context.go('/child/streak')),
          const SizedBox(height: 16),
          _section('SUPPORT'),
          _nav(context, Icons.accessibility_new_rounded, 'Accessibility', false,
              () => context.go('/accessibility')),
          _nav(context, Icons.person_rounded, 'Parent View', false,
              () => context.go('/parent')),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Text(t,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.sidebarText.withValues(alpha: 0.5),
              letterSpacing: 1)));

  Widget _nav(BuildContext ctx, IconData icon, String label, bool active,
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
          child: Row(children: [
            Icon(icon,
                size: 20,
                color: active ? AppColors.primary : AppColors.sidebarText),
            const SizedBox(width: 12),
            Text(label,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? AppColors.primary : AppColors.sidebarText)),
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

  Widget _buildTopNav(BuildContext context) {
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
        _topNav('Dashboard', false, () => context.go('/child')),
        _topNav('Lessons', true, () {}),
        _topNav('Progress', false, () {}),
        _topNav('Settings', false, () {}),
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

  Widget _topNav(String label, bool active, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
          onTap: onTap,
          child: Text(label,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppColors.textDark : AppColors.textSoft))));
}
