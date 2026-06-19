import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../config/secrets.dart';
import 'gemini_exception.dart';

export 'gemini_exception.dart';

class GeminiSpeakingResult {
  final String transcription;
  final int score;
  final int accuracyPercent;
  final String feedbackUz;
  final String pronunciationNotes;

  const GeminiSpeakingResult({
    required this.transcription,
    required this.score,
    required this.accuracyPercent,
    required this.feedbackUz,
    required this.pronunciationNotes,
  });

  factory GeminiSpeakingResult.fromJson(Map<String, dynamic> json) =>
      GeminiSpeakingResult(
        transcription: (json['transcription'] ?? '').toString(),
        score: _asInt(json['score']),
        accuracyPercent: _asInt(json['accuracy_percent']),
        feedbackUz: (json['feedback_uz'] ?? '').toString(),
        pronunciationNotes: (json['pronunciation_notes'] ?? '').toString(),
      );

  static int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.round();
    return int.tryParse(v.toString()) ?? 0;
  }
}

class GeminiSpeakingService {
  GeminiSpeakingService({
    this.model = 'gemini-2.5-flash',
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String model;
  final http.Client _client;

  Uri get _endpoint => Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        '$model:generateContent?key=${Secrets.geminiApiKey}',
      );

  /// Evaluates the given audio file against the task prompt and model answer.
  /// Returns a [GeminiSpeakingResult] or throws on network/parse errors.
  Future<GeminiSpeakingResult> evaluate({
    required File audioFile,
    required String taskPrompt,
    required String modelAnswer,
    String audioMimeType = 'audio/mp4',
  }) async {
    final bytes = await audioFile.readAsBytes();
    final base64Audio = base64Encode(bytes);

    final systemPrompt = '''
You are an English tutor evaluating a 4th grade student's spoken English.

Task given to student:
"$taskPrompt"

Model/sample answer the student was supposed to approximate:
"$modelAnswer"

Listen to the attached audio recording of the student speaking. Respond with ONLY a valid JSON object — no markdown, no code fences, no commentary before or after. Use this exact shape:

{
  "transcription": "<exact transcription of what the student said, in English>",
  "score": <integer 0-100: overall score considering content + pronunciation>,
  "accuracy_percent": <integer 0-100: how closely content matches the model answer>,
  "feedback_uz": "<1-2 short friendly sentences in Uzbek (Latin script) addressed to a 9-10 year old child>",
  "pronunciation_notes": "<brief note in English about any pronunciation issues; empty string if none>"
}

If the audio is silent or unintelligible, return score 0 with an empty transcription and a friendly encouraging feedback in Uzbek.
''';

    final body = {
      'contents': [
        {
          'parts': [
            {'text': systemPrompt},
            {
              'inline_data': {
                'mime_type': audioMimeType,
                'data': base64Audio,
              }
            },
          ]
        }
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'temperature': 0.4,
      }
    };

    final encoded = jsonEncode(body);
    http.Response? response;
    for (int attempt = 0; attempt < 2; attempt++) {
      response = await _client
          .post(
            _endpoint,
            headers: const {'Content-Type': 'application/json'},
            body: encoded,
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 503 &&
          response.statusCode != 502 &&
          response.statusCode != 500) {
        break;
      }
      await Future.delayed(const Duration(seconds: 2));
    }

    if (response == null || response.statusCode != 200) {
      throw GeminiException(
          _friendlyError(response?.statusCode ?? 0, response?.body ?? ''));
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw GeminiException('No candidates in response: ${response.body}');
    }
    final parts = (candidates.first as Map)['content']?['parts'] as List?;
    if (parts == null || parts.isEmpty) {
      throw GeminiException('No parts in candidate: ${response.body}');
    }
    final text = (parts.first as Map)['text']?.toString() ?? '';

    // Strip any accidental code fences / whitespace the model added anyway.
    final cleaned = text
        .replaceAll(RegExp(r'^```(?:json)?', multiLine: true), '')
        .replaceAll(RegExp(r'```$', multiLine: true), '')
        .trim();

    Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      throw GeminiException('Failed to parse JSON: $cleaned');
    }

    return GeminiSpeakingResult.fromJson(parsed);
  }

  void dispose() => _client.close();

  String _friendlyError(int status, String body) {
    switch (status) {
      case 400:
        return 'Noto\'g\'ri so\'rov. API key yoki audio formatida muammo.';
      case 401:
      case 403:
        return 'API kalit noto\'g\'ri yoki ruxsat yo\'q. Yangi kalit yarating.';
      case 429:
        return 'Gemini limit tugadi yoki bu model uchun ruxsat yo\'q. '
            'Keyinroq urinib ko\'ring yoki Google AI Studio\'dan yangi kalit yarating.';
      case 500:
      case 502:
      case 503:
        return 'Gemini serveri hozir ishlamayapti. Keyinroq urinib ko\'ring.';
      default:
        return 'Xatolik ($status). Internet aloqasini tekshiring.';
    }
  }
}

