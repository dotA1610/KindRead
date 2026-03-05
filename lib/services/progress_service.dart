import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads child stats, lesson history, achievements — used by dashboard screens.
class ProgressService {
  static final _firestore = FirebaseFirestore.instance;

  // ── GET CHILD STATS STREAM ─────────────────────────
  static Stream<Map<String, dynamic>> getChildStatsStream(String childId) {
    return _firestore
        .collection('children')
        .doc(childId)
        .snapshots()
        .map((snap) => snap.data() ?? {});
  }

  // ── GET LESSON HISTORY ─────────────────────────────
  static Future<List<Map<String, dynamic>>> getLessonHistory(
    String childId, {
    int limit = 20,
  }) async {
    final snap = await _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonHistory')
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ── GET LESSON HISTORY STREAM ──────────────────────
  static Stream<List<Map<String, dynamic>>> getLessonHistoryStream(
    String childId, {
    int limit = 20,
  }) {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonHistory')
        .orderBy('completedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  // ── GET TODAY'S ACTIVITY ───────────────────────────
  static Future<List<Map<String, dynamic>>> getTodayActivity(
      String childId) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    final snap = await _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonHistory')
        .where('completedAt', isGreaterThan: Timestamp.fromDate(startOfDay))
        .orderBy('completedAt', descending: true)
        .get();

    return snap.docs.map((d) => d.data()).toList();
  }

  // ── GET EARNED ACHIEVEMENTS STREAM ─────────────────
  static Stream<List<Map<String, dynamic>>> getAchievementsStream(
      String childId) {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('achievements')
        .orderBy('earnedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  // ── GET ALL ACHIEVEMENT DEFINITIONS ────────────────
  static Future<List<Map<String, dynamic>>> getAllAchievementDefs() async {
    final snap = await _firestore.collection('achievements').get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ── GET WRITING HISTORY ────────────────────────────
  static Future<List<Map<String, dynamic>>> getWritingHistory(
      String childId) async {
    final snap = await _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonHistory')
        .where('type', isEqualTo: 'writing')
        .orderBy('completedAt', descending: true)
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // ── GET STREAK CALENDAR DATA ───────────────────────
  static Future<Set<int>> getStreakDaysForMonth(
    String childId,
    int year,
    int month,
  ) async {
    // Get all lesson history for the month
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 0, 23, 59, 59);

    final snap = await _firestore
        .collection('children')
        .doc(childId)
        .collection('lessonHistory')
        .where('completedAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .where('completedAt',
            isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
        .get();

    final activeDays = <int>{};
    for (final doc in snap.docs) {
      final completedAt = (doc.data()['completedAt'] as Timestamp?)?.toDate();
      if (completedAt != null) {
        activeDays.add(completedAt.day);
      }
    }
    return activeDays;
  }
}
