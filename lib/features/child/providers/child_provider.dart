import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/child_profile.dart';
import '../../../services/child_service.dart';

/// Child state provider — backed by Firestore.
/// Provides reactive child profile data to all screens.
final childProvider = StateNotifierProvider<ChildNotifier, ChildProfile>(
  (ref) => ChildNotifier(),
);

class ChildNotifier extends StateNotifier<ChildProfile> {
  ChildNotifier()
      : super(ChildProfile(
          id: '',
          parentUid: '',
          name: '',
          age: 8,
          avatarId: 'avatar_1',
          pin: '',
          lastActiveDate: DateTime.now(),
        ));

  String? _activeChildId;

  /// Load a child profile from Firestore by ID.
  Future<void> loadChild(String childId) async {
    _activeChildId = childId;
    final data = await ChildService.getChildProfile(childId);
    if (data != null) {
      state = _fromFirestore(data);
    }
  }

  /// Listen to real-time updates for a child.
  void listenToChild(String childId) {
    _activeChildId = childId;
    ChildService.getChildStream(childId).listen((data) {
      if (data != null && _activeChildId == childId) {
        state = _fromFirestore(data);
      }
    });
  }

  /// Convert Firestore map → ChildProfile model.
  ChildProfile _fromFirestore(Map<String, dynamic> data) {
    return ChildProfile(
      id: data['id'] ?? '',
      parentUid: data['parentUid'] ?? '',
      name: data['name'] ?? '',
      age: (data['age'] as num?)?.toInt() ?? 8,
      avatarId: data['avatarId'] ?? 'avatar_1',
      pin: '', // Never expose hashed PIN to state
      difficulty: data['overallDifficulty'] ?? 'easy',
      xp: (data['xp'] as num?)?.toInt() ?? 0,
      level: (data['level'] as num?)?.toInt() ?? 1,
      streakDays: (data['currentStreak'] as num?)?.toInt() ?? 0,
      lastActiveDate: DateTime.now(),
      lessonsCompleted: (data['totalLessonsCompleted'] as num?)?.toInt() ?? 0,
      readingLessonsCompleted:
          (data['readingLessonsCompleted'] as num?)?.toInt() ?? 0,
      writingLessonsCompleted:
          (data['writingLessonsCompleted'] as num?)?.toInt() ?? 0,
      phonicsLessonsCompleted:
          (data['phonicsLessonsCompleted'] as num?)?.toInt() ?? 0,
      listeningLessonsCompleted:
          (data['listeningLessonsCompleted'] as num?)?.toInt() ?? 0,
      totalWordsWritten: (data['totalWordsWritten'] as num?)?.toInt() ?? 0,
      phonicsSoundsLearned:
          List<String>.from(data['phonicsSoundsLearned'] ?? []),
      starsEarned: (data['totalStarsEarned'] as num?)?.toInt() ?? 0,
    );
  }

  /// Update XP and level via Firestore.
  Future<void> addXp(int amount) async {
    if (_activeChildId == null) return;
    // Optimistic local update
    var newXp = state.xp + amount;
    var newLevel = state.level;
    while (newXp >= 200) {
      newXp -= 200;
      newLevel++;
    }
    state = state.copyWith(xp: newXp, level: newLevel);

    // Persist to Firestore
    await ChildService.updateChild(_activeChildId!, {
      'xp': state.xp + amount,
    });
  }

  void addStars(int stars) {
    state = state.copyWith(starsEarned: state.starsEarned + stars);
  }

  void completeLesson() {
    state = state.copyWith(
      lessonsCompleted: state.lessonsCompleted + 1,
      lastActiveDate: DateTime.now(),
    );
  }

  void incrementStreak() {
    state = state.copyWith(
      streakDays: state.streakDays + 1,
      lastActiveDate: DateTime.now(),
    );
  }

  /// Get the active child ID.
  String? get activeChildId => _activeChildId;
}
