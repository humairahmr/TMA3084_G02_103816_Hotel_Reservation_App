import 'package:firebase_ai/firebase_ai.dart';

/// Gemini model used through Firebase AI Logic (Gemini Developer API).
/// No API key is stored in the app: Firebase handles it.
const geminiModel = 'gemini-3.5-flash-lite';

const _instructions =
    'You are a friendly assistant for a hotel booking app in Kota Samarahan, '
    'Sarawak, Malaysia. Answer in at most 5 short sentences.';

Future<String> askGemini(String question) async {
  final model = FirebaseAI.googleAI().generativeModel(
    model: geminiModel,
    systemInstruction: Content.system(_instructions),
  );
  final response = await model.generateContent([Content.text(question)]);
  return response.text?.trim() ?? '';
}
