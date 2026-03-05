/// Prompt templates for Gemini AI lesson generation.
/// Each prompt returns a structured JSON response tailored to the child's profile.
class KindreadPrompts {
  // ── READING LESSON ─────────────────────────────────
  static String readingLessonPrompt({
    required int age,
    required String difficulty,
    required List<String> interests,
    required List<String> weakAreas,
    required List<String> recentTopics,
  }) {
    return '''
You are a children's literacy expert creating a reading lesson for a child with dyslexia.

Child Profile:
- Age: $age years old
- Reading Level: $difficulty
- Interests: ${interests.isEmpty ? 'animals, adventure, space' : interests.join(', ')}
- Areas to improve: ${weakAreas.isEmpty ? 'general reading fluency' : weakAreas.join(', ')}
- Recent lesson topics (avoid repeating): ${recentTopics.join(', ')}

Create an engaging reading lesson. Return ONLY valid JSON with this exact structure:
{
  "title": "Story Title Here",
  "type": "reading",
  "difficulty": "$difficulty",
  "emoji": "📖",
  "duration": 10,
  "passage": "A short story of 80-150 words appropriate for the child's age and reading level. Use short sentences. Avoid complex vocabulary. Make it fun and engaging. Include dialogue if possible.",
  "questions": [
    {
      "question": "Comprehension question about the story?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 0
    },
    {
      "question": "Another question?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 1
    },
    {
      "question": "A third question?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 2
    }
  ]
}

Rules:
- For "easy": Use 3-5 letter words, simple sentences, 80-100 words.
- For "medium": Use 4-7 letter words, compound sentences, 100-130 words.
- For "hard": Use varied vocabulary, complex sentences, 130-150 words.
- Questions should test comprehension, not memorization of specific words.
- All answer options should be plausible but only one correct.
- DO NOT use the topic "${recentTopics.isNotEmpty ? recentTopics.last : 'none'}".
''';
  }

  // ── WRITING LESSON ─────────────────────────────────
  static String writingLessonPrompt({
    required int age,
    required String difficulty,
    required List<String> interests,
    required String writingLevel,
  }) {
    return '''
You are a children's writing coach creating a writing exercise for a child with dyslexia.

Child Profile:
- Age: $age years old
- Overall Level: $difficulty
- Writing Level: $writingLevel
- Interests: ${interests.isEmpty ? 'animals, adventure' : interests.join(', ')}

Create an engaging writing prompt. Return ONLY valid JSON:
{
  "title": "Writing Exercise Title",
  "type": "writing",
  "difficulty": "$difficulty",
  "emoji": "✏️",
  "duration": 12,
  "prompt": "A fun, specific writing prompt that inspires the child to write. Should be 1-2 sentences.",
  "hints": [
    "A helpful hint to get started",
    "Another hint about what to include",
    "A final hint about how to end"
  ],
  "minWords": 20,
  "maxWords": 100,
  "exampleStart": "An example first sentence to inspire the child..."
}

Rules:
- For "developing": Very simple prompt, suggest they write 1-3 sentences.
- For "easy": Simple prompt, 3-5 sentences expected.
- For "medium": More detailed prompt, a short paragraph expected.
- For "hard": Creative prompt, multiple paragraphs expected.
- ALWAYS relate to the child's interests.
- Use encouraging, positive language.
''';
  }

  // ── PHONICS LESSON ─────────────────────────────────
  static String phonicsLessonPrompt({
    required int age,
    required String difficulty,
    required List<String> missedSounds,
    required List<String> learnedSounds,
  }) {
    // Pick a target sound
    final targetSounds = missedSounds.isNotEmpty
        ? missedSounds
        : ['sh', 'th', 'ch', 'ph', 'wh', 'ck', 'ai', 'oa', 'ee', 'oo'];
    // Filter out already learned
    final available =
        targetSounds.where((s) => !learnedSounds.contains(s)).toList();
    final focus = available.isNotEmpty ? available.first : 'sh';

    return '''
You are a phonics expert creating a lesson for a child with dyslexia.

Child Profile:
- Age: $age years old
- Phonics Level: $difficulty
- Focus sound: "$focus"
- Already learned: ${learnedSounds.join(', ')}

Create a phonics lesson focused on the "$focus" sound. Return ONLY valid JSON:
{
  "title": "Learning the $focus Sound",
  "type": "phonics",
  "difficulty": "$difficulty",
  "emoji": "🔤",
  "duration": 8,
  "targetSound": "$focus",
  "explanation": "A child-friendly explanation of how to make this sound, 1-2 sentences.",
  "exampleWords": ["word1", "word2", "word3", "word4", "word5", "word6"],
  "questions": [
    {
      "question": "Which word starts with the $focus sound?",
      "options": ["correct_word", "wrong1", "wrong2", "wrong3"],
      "correctIndex": 0
    },
    {
      "question": "Which word has the $focus sound in it?",
      "options": ["wrong1", "correct_word", "wrong2", "wrong3"],
      "correctIndex": 1
    },
    {
      "question": "Which word does NOT have the $focus sound?",
      "options": ["has_sound1", "has_sound2", "does_not_have", "has_sound3"],
      "correctIndex": 2
    }
  ]
}

Rules:
- Use age-appropriate vocabulary.
- Example words should clearly feature the target sound.
- Wrong answers in questions should be plausible but clearly different sounds.
- Make it fun — use words kids would enjoy (animals, food, toys).
''';
  }

  // ── LISTENING LESSON ───────────────────────────────
  static String listeningLessonPrompt({
    required int age,
    required String difficulty,
    required List<String> interests,
    required List<String> recentTopics,
  }) {
    return '''
You are a storyteller creating an audio story lesson for a child with dyslexia.

Child Profile:
- Age: $age years old
- Level: $difficulty
- Interests: ${interests.isEmpty ? 'animals, adventure, magic' : interests.join(', ')}
- Recent topics (avoid): ${recentTopics.join(', ')}

Create a narrated story lesson. Return ONLY valid JSON:
{
  "title": "Story Title Here",
  "type": "listening",
  "difficulty": "$difficulty",
  "emoji": "🎧",
  "duration": 10,
  "story": "A longer story of 150-250 words, designed to be read aloud by TTS. Use vivid descriptions, dialogue, and an engaging plot. Include a beginning, middle, and end.",
  "questions": [
    {
      "question": "Listening comprehension question?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 0
    },
    {
      "question": "Another question?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 1
    },
    {
      "question": "A third question?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 2
    }
  ]
}

Rules:
- Story should be longer than reading passages (designed for listening).
- Use descriptive language that paints pictures in the child's mind.
- Questions should test listening comprehension.
- DO NOT repeat recent topics.
- Make it magical, adventurous, or funny — kids should WANT to listen.
''';
  }

  // ── WRITING FEEDBACK ───────────────────────────────
  static String writingFeedbackPrompt({
    required String prompt,
    required String childWriting,
    required int age,
    required String writingLevel,
  }) {
    return '''
You are a kind, encouraging writing tutor for a $age-year-old child with dyslexia.

The writing prompt was: "$prompt"

The child wrote: "$childWriting"

Provide brief, encouraging feedback. Return ONLY valid JSON:
{
  "overallScore": 3,
  "feedback": "Great job! You wrote a really creative story about...",
  "strengths": ["Good use of...", "I loved how you..."],
  "suggestions": ["Next time, try to...", "You could also..."],
  "encouragement": "Keep writing — you're getting better every day! 🌟"
}

Rules:
- Score is 1-3 stars (1 = needs work, 2 = good effort, 3 = excellent).
- ALWAYS be positive and encouraging first.
- For dyslexic children: DO NOT criticize spelling. Focus on ideas and creativity.
- Keep feedback under 50 words.
- Keep each strength/suggestion under 15 words.
- Writing level: $writingLevel
''';
  }
}
