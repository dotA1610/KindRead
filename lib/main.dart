import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'services/gemini_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Gemini AI (replace with your actual API key)
  // TODO: Move API key to environment variable or Firebase Remote Config
  const geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );
  if (geminiApiKey.isNotEmpty) {
    GeminiService.initialize(geminiApiKey);
  }

  runApp(const ProviderScope(child: KindreadApp()));
}
