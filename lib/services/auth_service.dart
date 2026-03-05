import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Handles all authentication — Google Sign-In for parents, PIN for children.
class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _firestore = FirebaseFirestore.instance;
  static final _googleSignIn = GoogleSignIn();

  // ── PARENT: Google Sign In ─────────────────────────
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Create or update parent profile in Firestore
      await _createOrUpdateParentProfile(userCredential.user!);

      return userCredential;
    } catch (e) {
      debugPrint('Google Sign In error: $e');
      return null;
    }
  }

  static Future<void> _createOrUpdateParentProfile(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      // First time login — create profile
      await docRef.set({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoUrl': user.photoURL,
        'role': 'parent',
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
        'childIds': [],
      });
    } else {
      // Returning parent — update last login
      await docRef.update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ── GET PARENT PROFILE ─────────────────────────────
  static Future<Map<String, dynamic>?> getParentProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    return doc.exists ? doc.data() : null;
  }

  // ── SIGN OUT ───────────────────────────────────────
  static Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ── AUTH STATE STREAM ──────────────────────────────
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── CURRENT USER ──────────────────────────────────
  static User? get currentUser => _auth.currentUser;
}
