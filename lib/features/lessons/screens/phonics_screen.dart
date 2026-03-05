import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../child/providers/child_provider.dart';
import '../../../services/lesson_service.dart';

/// Phonics Practice — sound library grid + interactive quiz.
class PhonicsScreen extends ConsumerStatefulWidget {
  const PhonicsScreen({super.key});

  @override
  ConsumerState<PhonicsScreen> createState() => _PhonicsScreenState();
}

class _PhonicsScreenState extends ConsumerState<PhonicsScreen> {
  int? _selectedAnswer;
  final int _correctAnswer = 0; // "Cheese" for CH
  bool _isSaving = false;

  final Map<String, String> _allPhonicsSounds = {
    'SH': 'shell, ship',
    'TH': 'the, think',
    'CH': 'chair, cheese',
    'PH': 'phone, photo',
    'WH': 'when, where',
    'CK': 'clock, duck',
    'AI': 'rain, brain',
    'OA': 'boat, coat',
  };

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(childProvider);
    final learned = child.phonicsSoundsLearned;

    final dynamicCards = <_SoundCardData>[];
    bool activeFound = false;

    _allPhonicsSounds.forEach((sound, ex) {
      if (learned.contains(sound)) {
        dynamicCards.add(_SoundCardData(sound, ex, 'learned'));
      } else if (!activeFound) {
        dynamicCards.add(_SoundCardData(sound, ex, 'active'));
        activeFound = true;
      } else {
        dynamicCards.add(_SoundCardData(sound, ex, 'new'));
      }
    });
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
                            Text('🔤', style: TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Text(
                              'Phonics',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF7C4DFF),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Practice',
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
                          'Learn sounds and letters through fun games.',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textSoft),
                        ),
                        const SizedBox(height: 24),

                        // Sound Explorer banner
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFB388FF),
                                Color(0xFFD1C4E9),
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
                                'Sound Explorer 🔮',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'You\'ve learned ${learned.length} sounds so far. Keep going!',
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

                        // Sound Library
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
                                  Text(
                                    'Sound Library',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Color(0xFFEDE7F6),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${learned.length} / ${_allPhonicsSounds.length} learned',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF7C4DFF),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              GridView.count(
                                crossAxisCount: 4,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 1.3,
                                children: dynamicCards
                                    .asMap()
                                    .entries
                                    .map((e) => _SoundCard(
                                          data: e.value,
                                        )
                                            .animate()
                                            .fadeIn(
                                              delay: Duration(
                                                  milliseconds:
                                                      200 + e.key * 60),
                                              duration: 350.ms,
                                            )
                                            .scale(begin: Offset(0.95, 0.95)))
                                    .toList(),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                        const SizedBox(height: 28),

                        // Practice question
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color:
                                    AppColors.divider.withValues(alpha: 0.5)),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Which word starts with the "CH" sound?',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 24),
                              // CH bubble
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Color(0xFFEDE7F6),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    'CH',
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF7C4DFF),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              // Answer options
                              GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 4,
                                children: [
                                  _answerOption(0, '🧀', 'Cheese'),
                                  _answerOption(1, '🐕', 'Dog'),
                                  _answerOption(2, '🎈', 'Balloon'),
                                  _answerOption(3, '🌸', 'Flower'),
                                ],
                              ),
                              if (_selectedAnswer == _correctAnswer) ...[
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: _isSaving
                                      ? null
                                      : () async {
                                          setState(() => _isSaving = true);
                                          final newAchievements =
                                              await LessonService
                                                  .completeLesson(
                                            childId: child.id,
                                            lessonId:
                                                'phonics-${DateTime.now().millisecondsSinceEpoch}',
                                            lessonType: 'phonics',
                                            lessonTitle: 'Practice: CH Sound',
                                            starsEarned: 3,
                                            xpEarned: 25,
                                            answers: [],
                                          );
                                          if (mounted) {
                                            setState(() => _isSaving = false);
                                            // ignore: use_build_context_synchronously
                                            context
                                                .push('/child/reward', extra: {
                                              'xp': 25,
                                              'stars': 3,
                                              'achievements': newAchievements,
                                            });
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 14),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                  child: _isSaving
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2))
                                      : const Text(
                                          'Finish Practice ✓',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700),
                                        ),
                                ).animate().fadeIn().scale(),
                              ]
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

  Widget _answerOption(int index, String emoji, String label) {
    final isSelected = _selectedAnswer == index;
    final isCorrect = index == _correctAnswer;
    final showResult = _selectedAnswer != null;

    Color bgColor;
    Color borderColor;
    Color textColor;

    if (showResult && isSelected && isCorrect) {
      bgColor = AppColors.greenLight;
      borderColor = AppColors.green;
      textColor = AppColors.green;
    } else if (showResult && isSelected && !isCorrect) {
      bgColor = Color(0xFFFFEBEE);
      borderColor = AppColors.red;
      textColor = AppColors.red;
    } else if (showResult && isCorrect) {
      bgColor = AppColors.greenLight;
      borderColor = AppColors.green;
      textColor = AppColors.green;
    } else {
      bgColor = Color(0xFFFFF8E1);
      borderColor = Color(0xFFFFE082);
      textColor = AppColors.textDark;
    }

    return GestureDetector(
      onTap: _selectedAnswer == null
          ? () => setState(() => _selectedAnswer = index)
          : null,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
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
            child: Text(
              'kindread',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ),
          _section('LEARN'),
          _navItem(context, Icons.home_rounded, 'Home', false,
              () => context.go('/child')),
          _navItem(context, Icons.menu_book_rounded, 'Reading', false,
              () => context.go('/child/reading'),
              badge: 3),
          _navItem(context, Icons.edit_rounded, 'Writing', false,
              () => context.go('/child/writing')),
          _navItem(context, Icons.abc_rounded, 'Phonics', true, () {}),
          _navItem(context, Icons.headphones_rounded, 'Listen & Learn', false,
              () => context.go('/child/listen')),
          const SizedBox(height: 16),
          _section('MY JOURNEY'),
          _navItem(context, Icons.emoji_events_rounded, 'Achievements', false,
              () => context.go('/child/achievements')),
          _navItem(context, Icons.trending_up_rounded, 'My Progress', false,
              () => context.go('/child/progress')),
          _navItem(context, Icons.local_fire_department_rounded, 'Streak',
              false, () => context.go('/child/streak')),
          const SizedBox(height: 16),
          _section('SUPPORT'),
          _navItem(context, Icons.accessibility_new_rounded, 'Accessibility',
              false, () => context.go('/accessibility')),
          _navItem(context, Icons.person_rounded, 'Parent View', false,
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
                letterSpacing: 1)),
      );

  Widget _navItem(BuildContext ctx, IconData icon, String label, bool active,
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
              Text(label,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color:
                          active ? AppColors.primary : AppColors.sidebarText)),
              if (badge != null) ...[
                const Spacer(),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                      color: AppColors.red, shape: BoxShape.circle),
                  child: Center(
                      child: Text('$badge',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white))),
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
            bottom:
                BorderSide(color: AppColors.divider.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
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
        ],
      ),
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
                  color: active ? AppColors.textDark : AppColors.textSoft)),
        ),
      );
}

// ── Sound card data + widget ──
class _SoundCardData {
  final String sound;
  final String examples;
  final String status; // 'learned', 'active', 'new'
  const _SoundCardData(this.sound, this.examples, this.status);
}

class _SoundCard extends StatelessWidget {
  final _SoundCardData data;
  const _SoundCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isActive = data.status == 'active';
    final isLearned = data.status == 'learned';

    final bgColor = isActive
        ? Color(0xFFEDE7F6)
        : isLearned
            ? Colors.white
            : Colors.white;

    final borderColor = isActive
        ? Color(0xFF7C4DFF)
        : isLearned
            ? AppColors.green
            : AppColors.divider;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isActive ? 2 : 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            data.sound,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: isActive
                  ? Color(0xFF7C4DFF)
                  : isLearned
                      ? AppColors.green
                      : AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.examples,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSoft,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          _statusBadge(),
        ],
      ),
    );
  }

  Widget _statusBadge() {
    Color bgColor;
    Color textColor;
    String label;

    switch (data.status) {
      case 'learned':
        bgColor = AppColors.green;
        textColor = Colors.white;
        label = '✓ Learned';
        break;
      case 'active':
        bgColor = Color(0xFF7C4DFF);
        textColor = Colors.white;
        label = '▶ Active';
        break;
      default:
        bgColor = Color(0xFF7C4DFF);
        textColor = Colors.white;
        label = 'New';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
