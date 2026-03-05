import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/kindread_card.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../services/child_service.dart';

/// Parent Dashboard — child profile cards, activity summary, quick actions.
class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Parent Dashboard'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/child'),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(authProvider.notifier).signOut();
              context.go('/');
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign Out'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${auth.user?.displayName ?? "Parent"} 👋',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Here\'s how your children are doing this week.',
                  style: TextStyle(fontSize: 16, color: AppColors.textSoft),
                ),
                const SizedBox(height: 32),

                // ── Weekly summary ──
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        emoji: '📘',
                        label: 'Lessons This Week',
                        value: '7',
                        backgroundColor: AppColors.primaryLight,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: StatCard(
                        emoji: '⏱',
                        label: 'Time Spent',
                        value: '2.5h',
                        backgroundColor: AppColors.secondaryLight,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: StatCard(
                        emoji: '⭐',
                        label: 'Stars Earned',
                        value: '18',
                        backgroundColor: AppColors.greenLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ── Child cards ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Your Children',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {}, // TODO: Add child modal
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Child'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: ChildService.getChildrenStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child:
                            CircularProgressIndicator(color: AppColors.primary),
                      );
                    }
                    final children = snapshot.data ?? [];
                    if (children.isEmpty) {
                      return const KindreadCard(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No children added yet.',
                            style: TextStyle(color: AppColors.textSoft),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: children.map((data) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _childCard(
                            context,
                            name: data['name'] ?? 'Unknown',
                            age: (data['age'] as num?)?.toInt() ?? 0,
                            avatar:
                                data['avatarId'] == 'avatar_1' ? '👦' : '🧒',
                            level: (data['level'] as num?)?.toInt() ?? 1,
                            xp: (data['xp'] as num?)?.toInt() ?? 0,
                            streak:
                                (data['currentStreak'] as num?)?.toInt() ?? 0,
                            lessonsToday: 0,
                            readingProgress:
                                ((data['readingLessonsCompleted'] as num?)
                                            ?.toInt() ??
                                        0) /
                                    20.0,
                            writingProgress:
                                ((data['writingLessonsCompleted'] as num?)
                                            ?.toInt() ??
                                        0) /
                                    20.0,
                            phonicsProgress:
                                ((data['phonicsLessonsCompleted'] as num?)
                                            ?.toInt() ??
                                        0) /
                                    20.0,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // ── Recent Activity ──
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 16),
                KindreadCard(
                  child: Column(
                    children: [
                      _activityTile(
                        '📖',
                        'Alex completed "The Red Hat"',
                        'Reading · 15 min ago',
                        AppColors.green,
                      ),
                      const Divider(height: 1),
                      _activityTile(
                        '✏️',
                        'Alex started "My Favourite Day"',
                        'Writing · 1 hour ago',
                        AppColors.secondary,
                      ),
                      const Divider(height: 1),
                      _activityTile(
                        '🔤',
                        'Alex completed "Sounds: SH, TH, CH"',
                        'Phonics · Yesterday',
                        AppColors.green,
                      ),
                      const Divider(height: 1),
                      _activityTile(
                        '⭐',
                        'Alex earned 3 stars!',
                        'Achievement · Yesterday',
                        AppColors.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _childCard(
    BuildContext context, {
    required String name,
    required int age,
    required String avatar,
    required int level,
    required int xp,
    required int streak,
    required int lessonsToday,
    required double readingProgress,
    required double writingProgress,
    required double phonicsProgress,
  }) {
    return KindreadCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.secondaryLight,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(avatar, style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$name · Age $age',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Level $level · $xp XP · $streak-day streak 🔥',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSoft,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                child: const Text('View Report'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: KindreadProgressBar(
                  progress: readingProgress,
                  label: '📖 Reading',
                  color: AppColors.primary,
                  showPercentage: true,
                  height: 8,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: KindreadProgressBar(
                  progress: writingProgress,
                  label: '✏️ Writing',
                  color: AppColors.secondary,
                  showPercentage: true,
                  height: 8,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: KindreadProgressBar(
                  progress: phonicsProgress,
                  label: '🔤 Phonics',
                  color: AppColors.green,
                  showPercentage: true,
                  height: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _activityTile(
    String emoji,
    String title,
    String subtitle,
    Color accentColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
