import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/child_provider.dart';
import '../../../services/progress_service.dart';
import 'package:intl/intl.dart';

/// My Streak — streak banner, calendar heatmap, milestones.
class StreakScreen extends ConsumerStatefulWidget {
  const StreakScreen({super.key});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends ConsumerState<StreakScreen> {
  Set<int> _streakDays = {};
  bool _isLoading = true;
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
    _loadStreakData();
  }

  Future<void> _loadStreakData() async {
    final childId = ref.read(childProvider).id;
    if (childId.isNotEmpty) {
      final days = await ProgressService.getStreakDaysForMonth(
          childId, _currentMonth.year, _currentMonth.month);
      if (mounted) {
        setState(() {
          _streakDays = days;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(childProvider);
    final today = DateTime.now().day;
    final isCurrentMonth = _currentMonth.month == DateTime.now().month &&
        _currentMonth.year == DateTime.now().year;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          _Sidebar(active: 'Streak'),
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
                            Text('📅', style: TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Text('My Streak',
                                style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary)),
                          ],
                        ).animate().fadeIn(duration: 400.ms),
                        const SizedBox(height: 6),
                        Text(
                          'Learning every day builds great habits!',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textSoft),
                        ),
                        const SizedBox(height: 24),

                        // Streak banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              Color(0xFFFFB347),
                              Color(0xFFFFC970),
                            ]),
                            borderRadius: BorderRadius.circular(
                                AppConstants.borderRadiusLarge),
                          ),
                          child: Column(
                            children: [
                              Text('🔥', style: TextStyle(fontSize: 44)),
                              const SizedBox(height: 8),
                              Text('${child.streakDays}',
                                  style: TextStyle(
                                      fontSize: 56,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white)),
                              Text('Day Streak',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white)),
                              const SizedBox(height: 8),
                              Text(
                                'Amazing! You\'ve been learning for ${child.streakDays} days in a row. Keep it up!',
                                style: TextStyle(
                                    fontSize: 14,
                                    color:
                                        Colors.white.withValues(alpha: 0.85)),
                              ),
                            ],
                          ),
                        )
                            .animate()
                            .fadeIn(delay: 100.ms, duration: 400.ms)
                            .slideY(begin: 0.05),
                        const SizedBox(height: 28),

                        // Calendar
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
                            children: [
                              // Month nav
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                      DateFormat('MMMM yyyy')
                                          .format(_currentMonth),
                                      style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark)),
                                  Row(
                                    children: [
                                      IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _currentMonth = DateTime(
                                                  _currentMonth.year,
                                                  _currentMonth.month - 1);
                                              _isLoading = true;
                                            });
                                            _loadStreakData();
                                          },
                                          icon: Icon(
                                              Icons.arrow_back_ios_rounded,
                                              size: 16,
                                              color: AppColors.textSoft)),
                                      IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _currentMonth = DateTime(
                                                  _currentMonth.year,
                                                  _currentMonth.month + 1);
                                              _isLoading = true;
                                            });
                                            _loadStreakData();
                                          },
                                          icon: Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 16,
                                              color: AppColors.textSoft)),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Day headers
                              Row(
                                children: [
                                  'Sun',
                                  'Mon',
                                  'Tue',
                                  'Wed',
                                  'Thu',
                                  'Fri',
                                  'Sat'
                                ]
                                    .map((d) => Expanded(
                                          child: Center(
                                            child: Text(d,
                                                style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: d == 'Tue'
                                                        ? AppColors.secondary
                                                        : AppColors.textSoft)),
                                          ),
                                        ))
                                    .toList(),
                              ),
                              const SizedBox(height: 8),
                              // Calendar grid
                              _isLoading
                                  ? const Padding(
                                      padding: EdgeInsets.all(32.0),
                                      child: CircularProgressIndicator(
                                          color: AppColors.primary),
                                    )
                                  : _buildCalendarGridTheme(
                                      today, isCurrentMonth),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                        const SizedBox(height: 28),

                        // Streak Milestones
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
                              Text('Streak Milestones',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark)),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                      child: _milestoneCard(
                                          '🔥',
                                          5,
                                          child.streakDays >= 5
                                              ? 'Reached!'
                                              : '${5 - child.streakDays} to go',
                                          child.streakDays >= 5)),
                                  const SizedBox(width: 16),
                                  Expanded(
                                      child: _milestoneCard(
                                          '⚡',
                                          10,
                                          child.streakDays >= 10
                                              ? 'Reached!'
                                              : '${10 - child.streakDays} to go',
                                          child.streakDays >= 10,
                                          locked: child.streakDays < 10)),
                                  const SizedBox(width: 16),
                                  Expanded(
                                      child: _milestoneCard(
                                          '🌟',
                                          30,
                                          child.streakDays >= 30
                                              ? 'Reached!'
                                              : 'Locked',
                                          child.streakDays >= 30,
                                          locked: child.streakDays < 30)),
                                  const SizedBox(width: 16),
                                  Expanded(
                                      child: _milestoneCard(
                                          '👑',
                                          100,
                                          child.streakDays >= 100
                                              ? 'Reached!'
                                              : 'Locked',
                                          child.streakDays >= 100,
                                          locked: child.streakDays < 100)),
                                ],
                              ),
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

  Widget _buildCalendarGridTheme(int today, bool isCurrentMonth) {
    // Determine the days in the current month
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    // Get the first weekday of the month (1 = Mon, 7 = Sun). Dart: Mon=1, Sun=7
    final firstWeekday =
        DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;
    // We want Sunday = 0
    final firstDayOffset = firstWeekday == 7 ? 0 : firstWeekday;
    final totalCells = ((daysInMonth + firstDayOffset + 6) ~/ 7) * 7;

    return Column(
      children: List.generate((totalCells / 7).ceil(), (week) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: List.generate(7, (dayOfWeek) {
              final cellIndex = week * 7 + dayOfWeek;
              final day = cellIndex - firstDayOffset + 1;

              if (day < 1 || day > daysInMonth) {
                return Expanded(child: SizedBox(height: 70));
              }

              final isStreak = _streakDays.contains(day);
              final isToday = isCurrentMonth && day == today;

              Color bgColor;
              Color textColor;
              if (isToday) {
                bgColor = Color(0xFFDCE8F8);
                textColor = AppColors.primary;
              } else if (isStreak) {
                bgColor = Color(0xFFFFB347);
                textColor = Colors.white;
              } else {
                bgColor = Color(0xFFFFF5EB);
                textColor = AppColors.textSoft;
              }

              return Expanded(
                child: Container(
                  height: 70,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        bottom: 8,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ),
                      ),
                      if (isStreak)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Text('🔥', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _milestoneCard(String emoji, int days, String status, bool reached,
      {bool locked = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: reached ? Color(0xFFFFF3E0) : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: reached
              ? AppColors.secondary
              : locked
                  ? AppColors.divider.withValues(alpha: 0.3)
                  : AppColors.divider,
          width: reached ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(emoji,
              style: TextStyle(
                  fontSize: 28,
                  color: locked ? Colors.grey.withValues(alpha: 0.4) : null)),
          const SizedBox(height: 8),
          Text('$days',
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: reached
                      ? AppColors.secondary
                      : locked
                          ? AppColors.textHint
                          : AppColors.textDark)),
          const SizedBox(height: 4),
          Text('Days · $status',
              style: TextStyle(
                  fontSize: 12,
                  color: reached ? AppColors.secondary : AppColors.textSoft,
                  fontWeight: FontWeight.w500)),
        ],
      ),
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

// ── Sidebar ──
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
