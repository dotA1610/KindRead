import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/kindread_button.dart';
import '../providers/auth_provider.dart';
import '../../child/providers/child_provider.dart';
import 'package:go_router/go_router.dart';

/// Landing page — app intro with sign-in options.
class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // Auto-redirect when authenticated
    ref.listen(authProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage!.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.red,
          ),
        );
      } else if (next.isAuthenticated) {
        if (next.isChild) {
          ref.read(childProvider.notifier).listenToChild(next.childId!);
          context.go('/child');
        } else {
          // If we have a user but no role yet, they go to role select.
          // In Kindread, default is parent, so we go to parent dashboard.
          context.go('/parent');
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // Logo area
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Center(
                  child: Text('📖', style: TextStyle(fontSize: 48)),
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .scale(begin: const Offset(0.8, 0.8)),

              const SizedBox(height: 24),

              // App name
              const Text(
                'kindread',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                  letterSpacing: -1,
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 600.ms),

              const SizedBox(height: 12),

              const Text(
                'Learning to read, the kind way',
                style: TextStyle(
                  fontSize: 20,
                  color: AppColors.textSoft,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 600.ms),

              const SizedBox(height: 16),

              // Feature pills
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _featurePill('📚 Reading', AppColors.primaryLight),
                  _featurePill('✏️ Writing', AppColors.secondaryLight),
                  _featurePill('🔤 Phonics', AppColors.greenLight),
                  _featurePill('♿ Accessible', AppColors.redLight),
                ],
              ).animate().fadeIn(delay: 600.ms, duration: 600.ms),

              const SizedBox(height: 48),

              // Sign in buttons
              SizedBox(
                width: 360,
                child: Column(
                  children: [
                    // Google Sign In (Parent / Teacher)
                    KindreadButton(
                      label: 'Sign In with Google',
                      icon: Icons.login_rounded,
                      isLoading: authState.isLoading,
                      width: double.infinity,
                      onPressed: () {
                        ref.read(authProvider.notifier).signInWithGoogle();
                      },
                    ),

                    const SizedBox(height: 16),

                    // Divider
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.divider,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'or',
                            style: TextStyle(
                              color: AppColors.textSoft,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.divider,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Child PIN login
                    KindreadButton(
                      label: 'I\'m a kid! Enter PIN',
                      icon: Icons.child_care_rounded,
                      backgroundColor: AppColors.secondary,
                      isOutlined: false,
                      width: double.infinity,
                      onPressed: () {
                        context.go('/child-pin');
                      },
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 800.ms, duration: 600.ms)
                  .slideY(begin: 0.1, curve: Curves.easeOut),

              const SizedBox(height: 40),

              // Footer
              const Text(
                'Designed for children with dyslexia and learning disabilities',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textHint),
              ).animate().fadeIn(delay: 1000.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featurePill(String label, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
