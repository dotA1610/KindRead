import 'package:equatable/equatable.dart';

/// User model for authenticated users (parents & teachers).
class AppUser extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String role; // "parent" or "teacher"
  final DateTime createdAt;
  final String? photoUrl;
  final List<String> childIds;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    required this.createdAt,
    this.photoUrl,
    this.childIds = const [],
  });

  bool get isParent => role == 'parent';
  bool get isTeacher => role == 'teacher';

  AppUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? role,
    DateTime? createdAt,
    String? photoUrl,
    List<String>? childIds,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      photoUrl: photoUrl ?? this.photoUrl,
      childIds: childIds ?? this.childIds,
    );
  }

  /// Create from Firestore document.
  factory AppUser.fromFirestore(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      role: data['role'] ?? 'parent',
      createdAt: DateTime.now(),
      photoUrl: data['photoUrl'],
      childIds: List<String>.from(data['childIds'] ?? []),
    );
  }

  @override
  List<Object?> get props =>
      [uid, email, displayName, role, createdAt, photoUrl, childIds];
}
