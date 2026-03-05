import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Run this function ONCE to populate the /achievements collection in Firestore.
Future<void> seedAchievements() async {
  final firestore = FirebaseFirestore.instance;
  final batch = firestore.batch();

  final achievements = [
    // MILESTONE BADGES
    {
      'id': 'first_step',
      'name': 'First Step',
      'description': 'Complete your very first lesson',
      'icon': '🌟',
      'type': 'milestone',
      'tier': 'none',
      'rule': {
        'metric': 'totalLessonsCompleted',
        'operator': 'gte',
        'value': 1
      },
      'xpReward': 50,
    },
    {
      'id': 'bookworm',
      'name': 'Bookworm',
      'description': 'Complete 5 reading lessons',
      'icon': '📚',
      'type': 'milestone',
      'tier': 'none',
      'rule': {
        'metric': 'readingLessonsCompleted',
        'operator': 'gte',
        'value': 5
      },
      'xpReward': 100,
    },
    {
      'id': 'on_fire',
      'name': 'On Fire',
      'description': 'Reach a 5 day streak',
      'icon': '🔥',
      'type': 'milestone',
      'tier': 'none',
      'rule': {'metric': 'currentStreak', 'operator': 'gte', 'value': 5},
      'xpReward': 100,
    },
    {
      'id': 'word_wizard',
      'name': 'Word Wizard',
      'description': 'Write 100 words total',
      'icon': '✏️',
      'type': 'milestone',
      'tier': 'none',
      'rule': {'metric': 'totalWordsWritten', 'operator': 'gte', 'value': 100},
      'xpReward': 75,
    },
    {
      'id': 'sound_star',
      'name': 'Sound Star',
      'description': 'Learn 10 phonics sounds',
      'icon': '🔤',
      'type': 'milestone',
      'tier': 'none',
      'rule': {
        'metric': 'phonicsSoundsLearned',
        'operator': 'gte',
        'value': 10
      },
      'xpReward': 100,
    },
    {
      'id': 'perfect_score',
      'name': 'Perfect Score',
      'description': 'Get all questions right in a lesson',
      'icon': '💯',
      'type': 'milestone',
      'tier': 'none',
      'rule': {
        'metric': 'consecutiveThreeStarLessons',
        'operator': 'gte',
        'value': 1
      },
      'xpReward': 75,
    },
    {
      'id': 'good_listener',
      'name': 'Good Listener',
      'description': 'Finish 3 audio stories',
      'icon': '🎧',
      'type': 'milestone',
      'tier': 'none',
      'rule': {
        'metric': 'listeningLessonsCompleted',
        'operator': 'gte',
        'value': 3
      },
      'xpReward': 75,
    },
    {
      'id': 'level_up_4',
      'name': 'Level Up',
      'description': 'Reach Level 4',
      'icon': '🏆',
      'type': 'milestone',
      'tier': 'none',
      'rule': {'metric': 'level', 'operator': 'gte', 'value': 4},
      'xpReward': 100,
    },

    // PROGRESSIVE BADGES — Streak
    {
      'id': 'streak_bronze',
      'name': 'Streak Keeper',
      'description': '7 day streak',
      'icon': '🔥',
      'type': 'progressive',
      'tier': 'bronze',
      'rule': {'metric': 'currentStreak', 'operator': 'gte', 'value': 7},
      'xpReward': 150,
    },
    {
      'id': 'streak_silver',
      'name': 'Streak Master',
      'description': '30 day streak',
      'icon': '🔥',
      'type': 'progressive',
      'tier': 'silver',
      'rule': {'metric': 'currentStreak', 'operator': 'gte', 'value': 30},
      'xpReward': 300,
    },
    {
      'id': 'streak_gold',
      'name': 'Streak Legend',
      'description': '100 day streak',
      'icon': '🔥',
      'type': 'progressive',
      'tier': 'gold',
      'rule': {'metric': 'currentStreak', 'operator': 'gte', 'value': 100},
      'xpReward': 1000,
    },

    // PROGRESSIVE BADGES — Stories
    {
      'id': 'story_collector',
      'name': 'Story Collector',
      'description': 'Read 20 stories',
      'icon': '📖',
      'type': 'progressive',
      'tier': 'silver',
      'rule': {
        'metric': 'readingLessonsCompleted',
        'operator': 'gte',
        'value': 20
      },
      'xpReward': 200,
    },
    {
      'id': 'graduate',
      'name': 'Graduate',
      'description': 'Complete 50 lessons total',
      'icon': '🎓',
      'type': 'progressive',
      'tier': 'gold',
      'rule': {
        'metric': 'totalLessonsCompleted',
        'operator': 'gte',
        'value': 50
      },
      'xpReward': 500,
    },
  ];

  for (final achievement in achievements) {
    final ref =
        firestore.collection('achievements').doc(achievement['id'] as String);
    batch.set(ref, {
      ...achievement,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  await batch.commit();
  debugPrint('✅ ${achievements.length} achievements seeded successfully!');
}
