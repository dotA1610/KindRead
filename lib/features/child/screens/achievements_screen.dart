import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/child_provider.dart';
import '../../../services/progress_service.dart';

/// Achievements page — badge grid + recent milestones.
class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  List<Map<String, dynamic>> _defs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDefs();
  }

  Future<void> _loadDefs() async {
    final defs = await ProgressService.getAllAchievementDefs();
    if (mounted) {
      setState(() {
        _defs = defs;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(childProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          _Sidebar(active: 'Achievements'),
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
                            Text('⭐', style: TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Text('Achievements',
                                style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark)),
                          ],
                        ).animate().fadeIn(duration: 400.ms),
                        const SizedBox(height: 6),
                        Text(
                          'Your badges and milestones — you\'ve earned these!',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textSoft),
                        ),
                        const SizedBox(height: 24),

                        // You're a Star banner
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
                                    Text('You\'re a Star! ✨',
                                        style: TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white)),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Keep completing lessons to unlock more badges.',
                                      style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                              StreamBuilder<List<Map<String, dynamic>>>(
                                stream: ProgressService.getAchievementsStream(
                                    child.id),
                                builder: (context, snapshot) {
                                  final earnedCount = snapshot.hasData
                                      ? snapshot.data!.length
                                      : 0;
                                  return Column(
                                    children: [
                                      Text('$earnedCount',
                                          style: TextStyle(
                                              fontSize: 36,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white)),
                                      Text('Badges Earned',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.white
                                                  .withValues(alpha: 0.85),
                                              fontWeight: FontWeight.w600)),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 100.ms, duration: 400.ms)
                            .slideY(begin: 0.05),
                        const SizedBox(height: 28),

                        // My Badges grid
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
                              Text('My Badges',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark)),
                              const SizedBox(height: 20),
                              StreamBuilder<List<Map<String, dynamic>>>(
                                stream: ProgressService.getAchievementsStream(
                                    child.id),
                                builder: (context, snapshot) {
                                  if (_isLoading || !snapshot.hasData) {
                                    return const Center(
                                        child: CircularProgressIndicator(
                                            color: AppColors.primary));
                                  }
                                  final earnedList = snapshot.data!;
                                  final earnedIds = earnedList
                                      .map((doc) =>
                                          doc['achievementId'] as String)
                                      .toSet();

                                  // Build badge data list from defs
                                  final badges = _defs.map((def) {
                                    final isEarned =
                                        earnedIds.contains(def['id']);
                                    return _BadgeData(
                                      def['icon'] ?? '⭐',
                                      def['name'] ?? 'Unknown',
                                      def['description'] ?? '',
                                      isEarned,
                                    );
                                  }).toList();

                                  return GridView.builder(
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 4,
                                      crossAxisSpacing: 16,
                                      mainAxisSpacing: 16,
                                      childAspectRatio: 1.1,
                                    ),
                                    itemCount: badges.length,
                                    itemBuilder: (ctx, i) => _BadgeCard(
                                      badge: badges[i],
                                    )
                                        .animate()
                                        .fadeIn(
                                            delay: Duration(
                                                milliseconds: 150 + i * 50),
                                            duration: 350.ms)
                                        .scale(begin: Offset(0.95, 0.95)),
                                  );
                                },
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                        const SizedBox(height: 28),

                        // Recent Milestones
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
                              Text('Recent Milestones',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark)),
                              const SizedBox(height: 16),
                              _milestone(
                                  '🔥',
                                  '5-Day Streak!',
                                  'You\'ve been learning every day for 5 days',
                                  '+50 XP',
                                  Color(0xFFFFEBEE),
                                  AppColors.red),
                              const Divider(height: 24),
                              _milestone(
                                  '📖',
                                  '5 Stories Read',
                                  'You\'ve completed 5 full reading lessons',
                                  '+100 XP',
                                  Color(0xFFE3F2FD),
                                  AppColors.primary),
                              const Divider(height: 24),
                              _milestone(
                                  '✏️',
                                  '100 Words Written',
                                  'You wrote over 100 words across all exercises',
                                  '+75 XP',
                                  Color(0xFFFCE4EC),
                                  Color(0xFFE91E63)),
                            ],
                          ),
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

  Widget _milestone(String emoji, String title, String subtitle, String xp,
      Color bgColor, Color xpColor) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: bgColor, borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(emoji, style: TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark)),
              Text(subtitle,
                  style: TextStyle(fontSize: 13, color: AppColors.textSoft)),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              color: xpColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Text(xp,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: xpColor)),
        ),
      ],
    );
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

// ── Badge data ──
class _BadgeData {
  final String emoji;
  final String name;
  final String description;
  final bool earned;
  const _BadgeData(this.emoji, this.name, this.description, this.earned);
}

class _BadgeCard extends StatelessWidget {
  final _BadgeData badge;
  const _BadgeCard({required this.badge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: badge.earned ? AppColors.white : Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: badge.earned
              ? AppColors.divider
              : AppColors.divider.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(badge.emoji,
              style: TextStyle(
                  fontSize: 32,
                  color: badge.earned
                      ? null
                      : Colors.grey.withValues(alpha: 0.5))),
          const SizedBox(height: 6),
          Text(badge.name,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color:
                      badge.earned ? AppColors.textDark : AppColors.textHint),
              textAlign: TextAlign.center),
          const SizedBox(height: 3),
          Text(badge.description,
              style: TextStyle(
                  fontSize: 11,
                  color:
                      badge.earned ? AppColors.textSoft : AppColors.textHint),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          if (badge.earned) ...[
            const SizedBox(height: 6),
            Text('✓ Earned',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.green)),
          ],
        ],
      ),
    );
  }
}

// ── Shared Sidebar ──
class _Sidebar extends StatelessWidget {
  final String active;
  const _Sidebar({required this.active});

  @override
  Widget build(BuildContext context) {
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
        ],
      ),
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
