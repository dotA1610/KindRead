import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Manages child profiles in Firestore.
class ChildService {
  static final _firestore = FirebaseFirestore.instance;

  // ── CREATE CHILD PROFILE ───────────────────────────
  static Future<String> createChildProfile({
    required String name,
    required int age,
    required String avatarId,
    required String pin,
    required List<String> interests,
  }) async {
    final parentUid = FirebaseAuth.instance.currentUser!.uid;
    final childRef = _firestore.collection('children').doc();
    final childId = childRef.id;

    final hashedPin = _hashPin(pin);

    await childRef.set({
      'id': childId,
      'parentUid': parentUid,
      'name': name,
      'age': age,
      'avatarId': avatarId,
      'pin': hashedPin,
      'interests': interests,
      'createdAt': FieldValue.serverTimestamp(),
      'assessmentCompleted': false,

      // Default learning profile
      'overallDifficulty': 'easy',
      'readingLevel': 'easy',
      'phonicsLevel': 'easy',
      'writingLevel': 'developing',
      'ttsReliance': 'medium',
      'weakAreas': [],
      'missedPhonics': [],
      'writingPreference': 'unknown',
      'recommendedFirstLesson': 'listening',

      // Progress — all start at 0
      'xp': 0,
      'level': 1,
      'currentStreak': 0,
      'longestStreak': 0,
      'lastActiveDate': '',
      'totalLessonsCompleted': 0,
      'readingLessonsCompleted': 0,
      'writingLessonsCompleted': 0,
      'phonicsLessonsCompleted': 0,
      'listeningLessonsCompleted': 0,
      'totalWordsWritten': 0,
      'totalStarsEarned': 0,
      'phonicsSoundsLearned': [],
      'consecutiveThreeStarLessons': 0,
      'recentLessonTopics': [],

      // Default accessibility settings
      'accessibility': {
        'dyslexicFont': true,
        'fontSize': 1.0,
        'bgColor': '#FFF8F0',
        'highContrast': false,
        'letterSpacing': 0.05,
        'ttsSpeed': 1.0,
      },
    });

    // Add child ID to parent's childIds array
    await _firestore.collection('users').doc(parentUid).update({
      'childIds': FieldValue.arrayUnion([childId]),
    });

    return childId;
  }

  // ── GET CHILD PROFILE ──────────────────────────────
  static Future<Map<String, dynamic>?> getChildProfile(String childId) async {
    final doc = await _firestore.collection('children').doc(childId).get();
    return doc.exists ? doc.data() : null;
  }

  // ── STREAM SINGLE CHILD ────────────────────────────
  static Stream<Map<String, dynamic>?> getChildStream(String childId) {
    return _firestore
        .collection('children')
        .doc(childId)
        .snapshots()
        .map((snap) => snap.exists ? snap.data() : null);
  }

  // ── GET ALL CHILDREN FOR PARENT ────────────────────
  static Stream<List<Map<String, dynamic>>> getChildrenStream() {
    final parentUid = FirebaseAuth.instance.currentUser!.uid;
    return _firestore
        .collection('children')
        .where('parentUid', isEqualTo: parentUid)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  // ── FIND CHILDREN BY PIN (for child login) ─────────
  static Future<Map<String, dynamic>?> findChildByPin(String pin) async {
    final hashedPin = _hashPin(pin);
    final snap = await _firestore
        .collection('children')
        .where('pin', isEqualTo: hashedPin)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty ? snap.docs.first.data() : null;
  }

  // ── VERIFY CHILD PIN ───────────────────────────────
  static Future<bool> verifyPin(String childId, String pin) async {
    final doc = await _firestore.collection('children').doc(childId).get();
    if (!doc.exists) return false;
    return doc.data()!['pin'] == _hashPin(pin);
  }

  // ── UPDATE CHILD AFTER ASSESSMENT ─────────────────
  static Future<void> updateChildAssessment(
    String childId,
    Map<String, dynamic> assessmentResult,
  ) async {
    await _firestore.collection('children').doc(childId).update({
      'assessmentCompleted': true,
      'assessmentDate': FieldValue.serverTimestamp(),
      ...assessmentResult,
    });
  }

  // ── UPDATE ACCESSIBILITY SETTINGS ─────────────────
  static Future<void> updateAccessibility(
    String childId,
    Map<String, dynamic> settings,
  ) async {
    await _firestore.collection('children').doc(childId).update({
      'accessibility': settings,
    });
  }

  // ── UPDATE CHILD FIELD ─────────────────────────────
  static Future<void> updateChild(
    String childId,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection('children').doc(childId).update(data);
  }

  // ── SIMPLE PIN HASH ────────────────────────────────
  static String _hashPin(String pin) {
    int hash = 0;
    for (var char in pin.codeUnits) {
      hash = (hash << 5) - hash + char;
      hash = hash & hash;
    }
    return hash.abs().toString();
  }
}
