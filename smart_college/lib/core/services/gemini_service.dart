import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

// Get API Key from .env file
String get _kGeminiApiKey =>
    dotenv.env['GEMINI_API_KEY'] ?? 'AIzaSyC7ttp248HGtUrxnQazcYckLeBQcdv1--I';

class GeminiService {
  // Models provided by the user's API key capabilities
  // We prioritize newer/faster models.
  static const List<String> _modelsToTry = [
    'gemini-2.5-flash',
    'gemini-2.0-flash',
    'gemini-flash-latest',
    'gemini-2.5-pro',
    'gemini-pro-latest',
    'gemini-2.0-flash-lite',
  ];

  late GenerativeModel _model;
  late ChatSession _chatSession;
  String _currentModelName = _modelsToTry.first;

  GeminiService() {
    _initializeModel(_currentModelName);
  }

  void _initializeModel(String modelName) {
    _model = GenerativeModel(model: modelName, apiKey: _kGeminiApiKey);
    _chatSession = _model.startChat();
    _currentModelName = modelName;
    print("GeminiService: Initialized with model $modelName");
  }

  Future<String?> sendMessage(String message) async {
    for (final modelName in _modelsToTry) {
      if (_currentModelName != modelName) {
        _initializeModel(modelName);
      }

      try {
        print("GeminiService: Sending message to $modelName...");
        final response = await _chatSession.sendMessage(Content.text(message));
        return response.text;
      } catch (e) {
        print('Gemini API Error with $modelName: $e');
        final errorStr = e.toString().toLowerCase();

        // If it's a "not found" or "not supported" error, try next model
        if (errorStr.contains('not found') ||
            errorStr.contains('not supported') ||
            errorStr.contains('404')) {
          // If this was the last model, return error
          if (modelName == _modelsToTry.last) {
            return "Error: All AI models failed. Please check your API key validity.\nDetails: $e";
          }
          // Otherwise continue loop to try next model
          print("GeminiService: Model $modelName failed, switching to next...");
          continue;
        }

        // If it's another error (e.g. Quota, Network), return immediately
        return "Error: $e";
      }
    }
    return "Error: Unexpected failure.";
  }
}

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});
