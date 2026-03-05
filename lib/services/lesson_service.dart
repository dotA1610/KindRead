import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'gemini_service.dart';
import 'kindread_prompts.dart';

/// Manages lesson queue, completion, stats, streaks, and achievements.
class LessonService {
  static final _firestore = FirebaseFirestore.instance;
  static const _queueSize = 3;

  // ── GET LESSON QUEUE ───────────────────────────────
  static Stream<List<Map<String, dynamic>>> getLessonQueueStream(
      String childId) {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonQueue')
        .where('status', isEqualTo: 'ready')
        .orderBy('generatedAt')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  // ── GET LESSON QUEUE (one-time) ────────────────────
  static Future<List<Map<String, dynamic>>> getLessonQueue(
      String childId) async {
    final snap = await _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonQueue')
        .where('status', isEqualTo: 'ready')
        .orderBy('generatedAt')
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ── CHECK & REFILL QUEUE ───────────────────────────
  static Future<void> checkAndRefillQueue(String childId) async {
    try {
      final queueSnap = await _firestore
          .collection('children')
          .doc(childId)
          .collection('lessonQueue')
          .where('status', isEqualTo: 'ready')
          .get();

      final currentSize = queueSnap.docs.length;
      final needed = _queueSize - currentSize;

      if (needed <= 0) return;

      final childDoc =
          await _firestore.collection('children').doc(childId).get();
      if (!childDoc.exists) return;
      final child = childDoc.data()!;

      for (int i = 0; i < needed; i++) {
        await _generateAndQueueLesson(childId, child);
      }
    } catch (e) {
      debugPrint('Error refilling queue: $e');
    }
  }

  // ── GENERATE ONE LESSON ────────────────────────────
  static Future<void> _generateAndQueueLesson(
    String childId,
    Map<String, dynamic> child,
  ) async {
    final types = ['reading', 'listening', 'phonics', 'writing'];
    final completedCounts = [
      child['readingLessonsCompleted'] ?? 0,
      child['listeningLessonsCompleted'] ?? 0,
      child['phonicsLessonsCompleted'] ?? 0,
      child['writingLessonsCompleted'] ?? 0,
    ];

    int minIndex = 0;
    for (int i = 1; i < completedCounts.length; i++) {
      if (completedCounts[i] < completedCounts[minIndex]) minIndex = i;
    }
    final lessonType = types[minIndex];

    String prompt;
    switch (lessonType) {
      case 'reading':
        prompt = KindreadPrompts.readingLessonPrompt(
          age: child['age'] ?? 8,
          difficulty: child['readingLevel'] ?? 'easy',
          interests: List<String>.from(child['interests'] ?? []),
          weakAreas: List<String>.from(child['weakAreas'] ?? []),
          recentTopics: List<String>.from(child['recentLessonTopics'] ?? []),
        );
        break;
      case 'writing':
        prompt = KindreadPrompts.writingLessonPrompt(
          age: child['age'] ?? 8,
          difficulty: child['overallDifficulty'] ?? 'easy',
          interests: List<String>.from(child['interests'] ?? []),
          writingLevel: child['writingLevel'] ?? 'developing',
        );
        break;
      case 'phonics':
        prompt = KindreadPrompts.phonicsLessonPrompt(
          age: child['age'] ?? 8,
          difficulty: child['phonicsLevel'] ?? 'easy',
          missedSounds: List<String>.from(child['missedPhonics'] ?? []),
          learnedSounds: List<String>.from(child['phonicsSoundsLearned'] ?? []),
        );
        break;
      case 'listening':
      default:
        prompt = KindreadPrompts.listeningLessonPrompt(
          age: child['age'] ?? 8,
          difficulty: child['readingLevel'] ?? 'easy',
          interests: List<String>.from(child['interests'] ?? []),
          recentTopics: List<String>.from(child['recentLessonTopics'] ?? []),
        );
    }

    final lessonContent = await GeminiService.generate(prompt);

    final lessonRef = _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonQueue')
        .doc();

    await lessonRef.set({
      'id': lessonRef.id,
      'type': lessonType,
      'title': lessonContent['title'] ?? 'New Lesson',
      'difficulty': child['overallDifficulty'] ?? 'easy',
      'content': lessonContent,
      'generatedAt': FieldValue.serverTimestamp(),
      'status': 'ready',
    });
  }

  // ── COMPLETE A LESSON ──────────────────────────────
  static Future<List<Map<String, dynamic>>> completeLesson({
    required String childId,
    required String lessonId,
    required String lessonType,
    required String lessonTitle,
    required int starsEarned,
    required int xpEarned,
    required List<int> answers,
    String? writingSubmission,
    String? writingFeedback,
    bool ttsUsed = false,
    int wordsWritten = 0,
    String? learnedSound,
  }) async {
    final batch = _firestore.batch();
    final childRef = _firestore.collection('children').doc(childId);

    // 1. Move lesson from queue to history
    final queueRef = childRef.collection('lessonQueue').doc(lessonId);
    final historyRef = childRef.collection('lessonHistory').doc(lessonId);

    batch.set(historyRef, {
      'id': lessonId,
      'type': lessonType,
      'title': lessonTitle,
      'completedAt': FieldValue.serverTimestamp(),
      'starsEarned': starsEarned,
      'xpEarned': xpEarned,
      'answers': answers,
      'writingSubmission': writingSubmission,
      'writingFeedback': writingFeedback,
      'ttsUsed': ttsUsed,
    });

    batch.delete(queueRef);

    // 2. Update child stats
    final today = DateTime.now().toIso8601String().split('T')[0];
    batch.update(childRef, {
      'totalLessonsCompleted': FieldValue.increment(1),
      '${lessonType}LessonsCompleted': FieldValue.increment(1),
      'totalStarsEarned': FieldValue.increment(starsEarned),
      'xp': FieldValue.increment(xpEarned),
      'lastActiveDate': today,
      'totalWordsWritten': FieldValue.increment(wordsWritten),
      if (learnedSound != null)
        'phonicsSoundsLearned': FieldValue.arrayUnion([learnedSound]),
      'consecutiveThreeStarLessons':
          starsEarned == 3 ? FieldValue.increment(1) : 0,
      'recentLessonTopics': FieldValue.arrayUnion([lessonTitle]),
    });

    await batch.commit();

    // 3. Update level
    await _updateLevel(childId);

    // 4. Update streak
    await _updateStreak(childId, today);

    // 5. Check achievements
    final newAchievements = await _checkAchievements(childId);

    // 6. Refill queue in background
    checkAndRefillQueue(childId);

    return newAchievements;
  }

  // ── UPDATE LEVEL ───────────────────────────────────
  static Future<void> _updateLevel(String childId) async {
    final doc = await _firestore.collection('children').doc(childId).get();
    final xp = (doc.data()!['xp'] as num).toInt();
    final newLevel = (xp / 200).floor() + 1;

    await _firestore.collection('children').doc(childId).update({
      'level': newLevel,
    });
  }

  // ── UPDATE STREAK ──────────────────────────────────
  static Future<void> _updateStreak(String childId, String today) async {
    final doc = await _firestore.collection('children').doc(childId).get();
    final data = doc.data()!;
    final lastActive = data['lastActiveDate'] as String? ?? '';
    final currentStreak = (data['currentStreak'] as num?)?.toInt() ?? 0;
    final longestStreak = (data['longestStreak'] as num?)?.toInt() ?? 0;

    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .split('T')[0];

    int newStreak;
    if (lastActive == yesterday) {
      newStreak = currentStreak + 1;
    } else if (lastActive == today) {
      newStreak = currentStreak;
    } else {
      newStreak = 1;
    }

    await _firestore.collection('children').doc(childId).update({
      'currentStreak': newStreak,
      'longestStreak': newStreak > longestStreak ? newStreak : longestStreak,
    });
  }

  // ── CHECK ACHIEVEMENTS ─────────────────────────────
  static Future<List<Map<String, dynamic>>> _checkAchievements(
      String childId) async {
    final childDoc = await _firestore.collection('children').doc(childId).get();
    final child = childDoc.data()!;

    final allAchievements = await _firestore.collection('achievements').get();
    final earnedSnap = await _firestore
        .collection('children')
        .doc(childId)
        .collection('achievements')
        .get();

    final earnedIds = earnedSnap.docs.map((d) => d.id).toSet();
    final newlyEarned = <Map<String, dynamic>>[];

    for (final doc in allAchievements.docs) {
      final achievement = doc.data();
      final achievementId = doc.id;

      if (earnedIds.contains(achievementId)) continue;

      final rule = achievement['rule'] as Map<String, dynamic>?;
      if (rule == null) continue;

      final metric = rule['metric'] as String;
      final operator = rule['operator'] as String;
      final value = (rule['value'] as num).toInt();

      int childValue = 0;
      if (metric == 'phonicsSoundsLearned') {
        childValue = (child[metric] as List?)?.length ?? 0;
      } else {
        childValue = (child[metric] as num?)?.toInt() ?? 0;
      }

      bool earned = false;
      if (operator == 'gte') earned = childValue >= value;
      if (operator == 'eq') earned = childValue == value;

      if (earned) {
        await _firestore
            .collection('children')
            .doc(childId)
            .collection('achievements')
            .doc(achievementId)
            .set({
          'achievementId': achievementId,
          'name': achievement['name'],
          'icon': achievement['icon'],
          'tier': achievement['tier'],
          'xpAwarded': achievement['xpReward'],
          'earnedAt': FieldValue.serverTimestamp(),
        });

        await _firestore.collection('children').doc(childId).update({
          'xp': FieldValue.increment((achievement['xpReward'] as num).toInt()),
        });

        newlyEarned.add(achievement);
      }
    }

    return newlyEarned;
  }
}
