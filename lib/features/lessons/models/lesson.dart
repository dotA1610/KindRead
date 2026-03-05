import 'package:equatable/equatable.dart';

/// Lesson model.
class Lesson extends Equatable {
  final String id;
  final String title;
  final String type; // reading, writing, phonics
  final String difficulty; // easy, medium, hard
  final int durationMinutes;
  final String passageText;
  final List<String> passageWords;
  final List<Question> questions;
  final int xpReward;
  final String? emoji;

  const Lesson({
    required this.id,
    required this.title,
    required this.type,
    required this.difficulty,
    required this.durationMinutes,
    required this.passageText,
    required this.passageWords,
    required this.questions,
    this.xpReward = 60,
    this.emoji,
  });

  @override
  List<Object?> get props => [id, title, type, difficulty];
}

/// Comprehension question.
class Question extends Equatable {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;

  const Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  @override
  List<Object?> get props => [id, question, options, correctIndex];
}

/// Progress record for a child on a specific lesson.
class LessonProgress extends Equatable {
  final String lessonId;
  final String childId;
  final bool completed;
  final int starsEarned;
  final int xpEarned;
  final DateTime? completedAt;
  final List<int> answers;
  final String status; // 'new', 'in_progress', 'done'

  const LessonProgress({
    required this.lessonId,
    required this.childId,
    this.completed = false,
    this.starsEarned = 0,
    this.xpEarned = 0,
    this.completedAt,
    this.answers = const [],
    this.status = 'new',
  });

  @override
  List<Object?> get props => [
    lessonId,
    childId,
    completed,
    starsEarned,
    xpEarned,
  ];
}
