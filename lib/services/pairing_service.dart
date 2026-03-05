import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

/// Manages pairing codes for linking child devices to parent accounts.
class PairingService {
  static final _firestore = FirebaseFirestore.instance;

  // ── GENERATE PAIRING CODE (child device) ──────────
  static Future<String> generatePairingCode() async {
    final code = _generateCode();
    final expiresAt = DateTime.now().add(const Duration(minutes: 5));

    await _firestore.collection('pairingCodes').doc(code).set({
      'code': code,
      'parentUid': null,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'used': false,
      'sessionToken': null,
    });

    return code;
  }

  // ── WATCH PAIRING CODE (child device polls this) ───
  static Stream<Map<String, dynamic>?> watchPairingCode(String code) {
    return _firestore
        .collection('pairingCodes')
        .doc(code)
        .snapshots()
        .map((snap) => snap.exists ? snap.data() : null);
  }

  // ── COMPLETE PAIRING (parent device) ──────────────
  static Future<bool> completePairing({
    required String code,
    required String childId,
  }) async {
    final parentUid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await _firestore.collection('pairingCodes').doc(code).get();

    if (!doc.exists) return false;

    final data = doc.data()!;
    final expiresAt = (data['expiresAt'] as Timestamp).toDate();

    if (DateTime.now().isAfter(expiresAt)) return false;
    if (data['used'] == true) return false;

    final sessionToken = _generateSessionToken();

    await _firestore.collection('children').doc(childId).update({
      'sessionToken': sessionToken,
    });

    await _firestore.collection('pairingCodes').doc(code).update({
      'used': true,
      'parentUid': parentUid,
      'sessionToken': sessionToken,
      'childId': childId,
    });

    return true;
  }

  // ── DELETE EXPIRED CODES ───────────────────────────
  static Future<void> cleanupExpiredCodes() async {
    final now = Timestamp.now();
    final expired = await _firestore
        .collection('pairingCodes')
        .where('expiresAt', isLessThan: now)
        .get();

    final batch = _firestore.batch();
    for (final doc in expired.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  static String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    final code =
        List.generate(4, (_) => chars[random.nextInt(chars.length)]).join();
    return 'KR-$code';
  }

  static String _generateSessionToken() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return List.generate(32, (_) => chars[random.nextInt(chars.length)]).join();
  }
}
