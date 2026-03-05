import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../../child/providers/child_provider.dart';

/// Child PIN login screen — 4-digit PIN with large friendly number pad.
class ChildPinScreen extends ConsumerStatefulWidget {
  const ChildPinScreen({super.key});

  @override
  ConsumerState<ChildPinScreen> createState() => _ChildPinScreenState();
}

class _ChildPinScreenState extends ConsumerState<ChildPinScreen> {
  String _pin = '';
  bool _error = false;
  bool _loading = false;

  void _onDigit(String digit) {
    if (_pin.length >= AppConstants.pinLength) return;
    setState(() {
      _pin += digit;
      _error = false;
    });
    if (_pin.length == AppConstants.pinLength) {
      _submit();
    }
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = false;
    });
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    final success = await ref.read(authProvider.notifier).signInAsChild(_pin);
    if (!mounted) return;
    setState(() => _loading = false);
    if (success) {
      final childId = ref.read(authProvider).childId;
      if (childId != null) {
        ref.read(childProvider.notifier).listenToChild(childId);
      }
      context.go('/child');
    } else {
      setState(() {
        _pin = '';
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.secondaryLight,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Center(
                  child: Text('🧒', style: TextStyle(fontSize: 40)),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Enter your PIN',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error
                    ? 'Oops! That PIN didn\'t work. Try again!'
                    : 'Type your 4-digit secret code',
                style: TextStyle(
                  fontSize: 16,
                  color: _error ? AppColors.red : AppColors.textSoft,
                  fontWeight: _error ? FontWeight.w600 : FontWeight.w400,
                ),
              ),

              const SizedBox(height: 32),

              // PIN dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(AppConstants.pinLength, (i) {
                  final filled = i < _pin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: filled ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: _error ? AppColors.red : AppColors.primary,
                        width: 2.5,
                      ),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),

              const SizedBox(height: 40),

              // Number pad
              if (_loading)
                const CircularProgressIndicator(color: AppColors.primary)
              else
                SizedBox(
                  width: 300,
                  child: Column(
                    children: [
                      for (var row in [
                        ['1', '2', '3'],
                        ['4', '5', '6'],
                        ['7', '8', '9'],
                        ['', '0', '⌫'],
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: row.map((key) {
                              if (key.isEmpty) {
                                return const SizedBox(width: 72, height: 72);
                              }
                              if (key == '⌫') {
                                return _numButton(
                                  child: const Icon(
                                    Icons.backspace_outlined,
                                    color: AppColors.textSoft,
                                    size: 26,
                                  ),
                                  onTap: _onDelete,
                                );
                              }
                              return _numButton(
                                child: Text(
                                  key,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                onTap: () => _onDigit(key),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),
              Text(
                'Hint: Ask your parent for your PIN 😊',
                style: TextStyle(fontSize: 14, color: AppColors.textHint),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numButton({required Widget child, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        child: Center(child: child),
      ),
    );
  }
}
