import 'package:equatable/equatable.dart';
import '../../accessibility/models/accessibility_settings.dart';

/// Child profile model.
class ChildProfile extends Equatable {
  final String id;
  final String parentUid;
  final String name;
  final int age;
  final String avatarId;
  final String pin;
  final String difficulty; // easy, medium, hard
  final int xp;
  final int level;
  final int streakDays;
  final DateTime lastActiveDate;
  final int lessonsCompleted;
  final int readingLessonsCompleted;
  final int writingLessonsCompleted;
  final int phonicsLessonsCompleted;
  final int listeningLessonsCompleted;
  final int totalWordsWritten;
  final List<String> phonicsSoundsLearned;
  final int starsEarned;
  final AccessibilitySettings accessibilitySettings;

  const ChildProfile({
    required this.id,
    required this.parentUid,
    required this.name,
    required this.age,
    required this.avatarId,
    required this.pin,
    this.difficulty = 'easy',
    this.xp = 0,
    this.level = 1,
    this.streakDays = 0,
    required this.lastActiveDate,
    this.lessonsCompleted = 0,
    this.readingLessonsCompleted = 0,
    this.writingLessonsCompleted = 0,
    this.phonicsLessonsCompleted = 0,
    this.listeningLessonsCompleted = 0,
    this.totalWordsWritten = 0,
    this.phonicsSoundsLearned = const [],
    this.starsEarned = 0,
    this.accessibilitySettings = const AccessibilitySettings(),
  });

  int get xpForNextLevel => level * 1000;
  double get xpProgress => xp / xpForNextLevel;

  ChildProfile copyWith({
    String? id,
    String? parentUid,
    String? name,
    int? age,
    String? avatarId,
    String? pin,
    String? difficulty,
    int? xp,
    int? level,
    int? streakDays,
    DateTime? lastActiveDate,
    int? lessonsCompleted,
    int? readingLessonsCompleted,
    int? writingLessonsCompleted,
    int? phonicsLessonsCompleted,
    int? listeningLessonsCompleted,
    int? totalWordsWritten,
    List<String>? phonicsSoundsLearned,
    int? starsEarned,
    AccessibilitySettings? accessibilitySettings,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      parentUid: parentUid ?? this.parentUid,
      name: name ?? this.name,
      age: age ?? this.age,
      avatarId: avatarId ?? this.avatarId,
      pin: pin ?? this.pin,
      difficulty: difficulty ?? this.difficulty,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      lessonsCompleted: lessonsCompleted ?? this.lessonsCompleted,
      readingLessonsCompleted:
          readingLessonsCompleted ?? this.readingLessonsCompleted,
      writingLessonsCompleted:
          writingLessonsCompleted ?? this.writingLessonsCompleted,
      phonicsLessonsCompleted:
          phonicsLessonsCompleted ?? this.phonicsLessonsCompleted,
      listeningLessonsCompleted:
          listeningLessonsCompleted ?? this.listeningLessonsCompleted,
      totalWordsWritten: totalWordsWritten ?? this.totalWordsWritten,
      phonicsSoundsLearned: phonicsSoundsLearned ?? this.phonicsSoundsLearned,
      starsEarned: starsEarned ?? this.starsEarned,
      accessibilitySettings:
          accessibilitySettings ?? this.accessibilitySettings,
    );
  }

  @override
  List<Object?> get props => [
        id,
        parentUid,
        name,
        age,
        avatarId,
        pin,
        difficulty,
        xp,
        level,
        streakDays,
        lastActiveDate,
        lessonsCompleted,
        readingLessonsCompleted,
        writingLessonsCompleted,
        phonicsLessonsCompleted,
        listeningLessonsCompleted,
        totalWordsWritten,
        phonicsSoundsLearned,
        starsEarned,
        accessibilitySettings,
      ];
}
