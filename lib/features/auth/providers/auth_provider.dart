import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import '../../../services/auth_service.dart';
import '../../../services/child_service.dart';

/// Auth state provider — Firebase-backed.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

class AuthState {
  final AppUser? user;
  final String? childId; // Active child profile ID
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.childId,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isAuthenticated => user != null || childId != null;
  bool get isChild => childId != null;
  bool get isParent => user?.role == 'parent';
  bool get isTeacher => user?.role == 'teacher';

  AuthState copyWith({
    AppUser? user,
    String? childId,
    bool? isLoading,
    String? errorMessage,
    bool clearUser = false,
    bool clearChild = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      childId: clearChild ? null : (childId ?? this.childId),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    // Listen to Firebase auth state changes
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    AuthService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        // Firebase user available → fetch profile
        final profile = await AuthService.getParentProfile();
        if (profile != null) {
          state = AuthState(
            user: AppUser(
              uid: profile['uid'] ?? firebaseUser.uid,
              email: profile['email'] ?? firebaseUser.email ?? '',
              displayName:
                  profile['displayName'] ?? firebaseUser.displayName ?? '',
              role: profile['role'] ?? 'parent',
              createdAt: DateTime.now(),
              photoUrl: profile['photoUrl'],
              childIds: List<String>.from(profile['childIds'] ?? []),
            ),
          );
        }
      }
      // Don't clear state if null — child might be logged in
    });
  }

  /// Google Sign-In for parents.
  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final credential = await AuthService.signInWithGoogle();
      if (credential == null) {
        state = state.copyWith(isLoading: false);
        return;
      }
      // Auth state listener handles the rest
    } catch (e) {
      state = AuthState(errorMessage: 'Sign in failed: $e');
    }
  }

  /// Child login with PIN — finds child profile in Firestore.
  Future<bool> signInAsChild(String pin) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final childData = await ChildService.findChildByPin(pin);
      if (childData != null) {
        state = AuthState(childId: childData['id']);
        return true;
      }
      state = AuthState(errorMessage: 'Wrong PIN. Try again!');
      return false;
    } catch (e) {
      state = AuthState(errorMessage: 'Login failed: $e');
      return false;
    }
  }

  /// Set active child (for parent switching between children).
  void setActiveChild(String childId) {
    state = state.copyWith(childId: childId);
  }

  /// Sign out — clears both parent and child state.
  Future<void> signOut() async {
    await AuthService.signOut();
    state = const AuthState();
  }

  // ── LEGACY MOCK METHODS (for screens not yet fully migrated) ──
  Future<void> signInAsParent() async => signInWithGoogle();

  Future<void> signInAsTeacher() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 500));
    state = AuthState(
      user: AppUser(
        uid: 'teacher-001',
        email: 'teacher@kindread.app',
        displayName: 'Ms. Johnson',
        role: 'teacher',
        createdAt: DateTime.now(),
      ),
    );
  }
}
