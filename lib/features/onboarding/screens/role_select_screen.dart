import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';

/// Role selection screen — shown after Google sign-in (mock).
class RoleSelectScreen extends ConsumerWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Welcome to KindRead! 👋',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'How will you be using the app?',
                style: TextStyle(fontSize: 18, color: AppColors.textSoft),
              ),
              const SizedBox(height: 48),

              // Role cards
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _roleCard(
                    emoji: '👨‍👩‍👧',
                    title: 'Parent',
                    subtitle: 'Create child profiles\n& track progress',
                    onTap: () async {
                      await ref.read(authProvider.notifier).signInAsParent();
                      if (context.mounted) context.go('/parent');
                    },
                  ),
                  const SizedBox(width: 24),
                  _roleCard(
                    emoji: '👩‍🏫',
                    title: 'Teacher',
                    subtitle: 'Manage classrooms\n& assign lessons',
                    onTap: () async {
                      await ref.read(authProvider.notifier).signInAsTeacher();
                      if (context.mounted) context.go('/parent');
                    },
                  ),
                ],
              ),

              const SizedBox(height: 32),
              TextButton(
                onPressed: () => context.go('/'),
                child: const Text('← Back to home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard({
    required String emoji,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 220,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSoft,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
