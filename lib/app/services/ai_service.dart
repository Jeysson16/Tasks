import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';

class AiService {
  late final GenerativeModel model;

  AiService() {
    String key = '';
    try {
      key = dotenv.env['GEMINI_API_KEY'] ?? '';
    } catch (_) {
      key = '';
    }
    model = GenerativeModel(model: 'gemini-1.5-pro', apiKey: key);
  }

  Future<Map<String, dynamic>> planDay({
    required Map<String, dynamic> userContext,
    required List<Map<String, dynamic>> activities,
    required Map<String, dynamic> analytics,
  }) async {
    final prompt = '''
Contexto usuario: $userContext
Actividades: $activities
Analytics: $analytics
Objetivo: Minimizar solapamientos y sobrecarga, respetar quiet_hours y prioridades.
Formato: JSON con campos {plan, suggestions, insistenceLevels}
''';
    final resp = await model.generateContent([Content.text(prompt)]);
    final text = resp.text ?? '{}';
    return jsonSafeDecode(text);
  }

  Map<String, dynamic> jsonSafeDecode(String s) {
    try {
      return Uri.decodeFull(s) == s ? _tryJson(s) : _tryJson(Uri.decodeFull(s));
    } catch (_) {
      return {};
    }
  }

  Map<String, dynamic> _tryJson(String s) {
    return Map<String, dynamic>.from(jsonDecode(s));
  }
}
