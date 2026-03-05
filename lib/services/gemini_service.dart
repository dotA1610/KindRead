import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// Handles all Gemini AI interactions for lesson generation.
class GeminiService {
  static GenerativeModel? _model;

  /// Initialize with API key. Call this once at app startup.
  static void initialize(String apiKey) {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.8,
        topP: 0.95,
        maxOutputTokens: 4096,
        responseMimeType: 'application/json',
      ),
    );
  }

  /// Generate lesson content from a prompt. Returns parsed JSON map.
  static Future<Map<String, dynamic>> generate(String prompt) async {
    if (_model == null) {
      debugPrint('GeminiService not initialized — returning fallback lesson');
      return _fallbackLesson();
    }

    try {
      final response = await _model!.generateContent([Content.text(prompt)]);
      final text = response.text;

      if (text == null || text.isEmpty) {
        debugPrint('Gemini returned empty response');
        return _fallbackLesson();
      }

      // Parse JSON response
      final parsed = jsonDecode(text) as Map<String, dynamic>;
      return parsed;
    } catch (e) {
      debugPrint('Gemini generation error: $e');
      return _fallbackLesson();
    }
  }

  /// Fallback lesson when Gemini is unavailable.
  static Map<String, dynamic> _fallbackLesson() {
    return {
      'title': 'The Friendly Fox',
      'type': 'reading',
      'difficulty': 'easy',
      'emoji': '🦊',
      'duration': 8,
      'passage': 'Once upon a time, there was a friendly fox named Felix. '
          'Felix loved to explore the forest near his home. '
          'Every morning, he would wake up early and run through the tall trees. '
          'One day, Felix found a small bird with a hurt wing. '
          'He gently picked up the bird and carried it to his den. '
          'Felix took care of the bird until it could fly again. '
          'When the bird flew away, Felix felt happy knowing he had helped a friend.',
      'questions': [
        {
          'question': 'What was the fox\'s name?',
          'options': ['Felix', 'Max', 'Sam', 'Leo'],
          'correctIndex': 0,
        },
        {
          'question': 'What did Felix find in the forest?',
          'options': [
            'A treasure',
            'A small bird',
            'A lost kitten',
            'A rainbow'
          ],
          'correctIndex': 1,
        },
        {
          'question': 'How did Felix help the bird?',
          'options': [
            'He fed it seeds',
            'He sang to it',
            'He took care of it until it could fly',
            'He called a vet'
          ],
          'correctIndex': 2,
        },
      ],
    };
  }
}
