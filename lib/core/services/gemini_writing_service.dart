import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/secrets.dart';
import 'gemini_exception.dart';

export 'gemini_exception.dart';

class GeminiWritingResult {
  final int score;
  final int grammarScore;
  final int contentScore;
  final int sentenceCount;
  final String feedbackUz;
  final String strengths;
  final String improvements;
  final String correctedText;

  const GeminiWritingResult({
    required this.score,
    required this.grammarScore,
    required this.contentScore,
    required this.sentenceCount,
    required this.feedbackUz,
    required this.strengths,
    required this.improvements,
    required this.correctedText,
  });

  factory GeminiWritingResult.fromJson(Map<String, dynamic> json) =>
      GeminiWritingResult(
        score: _asInt(json['score']),
        grammarScore: _asInt(json['grammar_score']),
        contentScore: _asInt(json['content_score']),
        sentenceCount: _asInt(json['sentence_count']),
        feedbackUz: (json['feedback_uz'] ?? '').toString(),
        strengths: (json['strengths'] ?? '').toString(),
        improvements: (json['improvements'] ?? '').toString(),
        correctedText: (json['corrected_text'] ?? '').toString(),
      );

  static int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.round();
    return int.tryParse(v.toString()) ?? 0;
  }
}

class GeminiWritingService {
  GeminiWritingService({
    this.model = 'gemini-2.5-flash',
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String model;
  final http.Client _client;

  Uri get _endpoint => Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        '$model:generateContent?key=${Secrets.geminiApiKey}',
      );

  Future<GeminiWritingResult> evaluate({
    required String userText,
    required String taskPrompt,
    required String sampleAnswer,
    required List<String> suggestedKeywords,
    required int minSentences,
  }) async {
    final systemPrompt = '''
You are a friendly English tutor evaluating a 4th grade Uzbek student's written English.

Task given to student:
"$taskPrompt"

Minimum sentences required: $minSentences
Suggested keywords: ${suggestedKeywords.join(', ')}
Sample answer:
"$sampleAnswer"

Student's written text:
"""
$userText
"""

Evaluate the writing. Respond with ONLY a valid JSON object — no markdown, no code fences. Use this exact shape:

{
  "score": <integer 0-100, overall score combining grammar, content, and effort>,
  "grammar_score": <integer 0-100, grammar + spelling + punctuation>,
  "content_score": <integer 0-100, how well the content addresses the task>,
  "sentence_count": <integer, number of complete sentences in the student's text>,
  "feedback_uz": "<1-2 warm, encouraging sentences in Uzbek (Latin script) for a 9-10 year old child>",
  "strengths": "<one short sentence in English, what the student did well>",
  "improvements": "<one short sentence in English, what to improve>",
  "corrected_text": "<improved version of the student's text, keeping their ideas but fixing grammar and style>"
}

If the text is empty or unintelligible, return score 0, empty strings for free fields, and a kind encouraging message in Uzbek.
Keep tone age-appropriate. Be specific and kind. Do not be harsh.
''';

    final body = {
      'contents': [
        {
          'parts': [
            {'text': systemPrompt},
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
          .timeout(const Duration(seconds: 45));
      if (response.statusCode != 503 &&
          response.statusCode != 502 &&
          response.statusCode != 500) {
        break;
      }
      await Future.delayed(const Duration(seconds: 2));
    }

    if (response == null || response.statusCode != 200) {
      throw GeminiException(
          _friendlyError(response?.statusCode ?? 0));
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw GeminiException('Javob bo\'sh keldi');
    }
    final parts = (candidates.first as Map)['content']?['parts'] as List?;
    if (parts == null || parts.isEmpty) {
      throw GeminiException('Javob formati noto\'g\'ri');
    }
    final text = (parts.first as Map)['text']?.toString() ?? '';

    final cleaned = text
        .replaceAll(RegExp(r'^```(?:json)?', multiLine: true), '')
        .replaceAll(RegExp(r'```$', multiLine: true), '')
        .trim();

    Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (_) {
      throw GeminiException('Javobni o\'qib bo\'lmadi');
    }

    return GeminiWritingResult.fromJson(parsed);
  }

  void dispose() => _client.close();

  String _friendlyError(int status) {
    switch (status) {
      case 400:
        return 'Noto\'g\'ri so\'rov. Matnda muammo bo\'lishi mumkin.';
      case 401:
      case 403:
        return 'API kalit noto\'g\'ri yoki ruxsat yo\'q.';
      case 429:
        return 'Gemini limit tugadi. Keyinroq urinib ko\'ring.';
      case 500:
      case 502:
      case 503:
        return 'Gemini serveri hozir ishlamayapti.';
      default:
        return 'Xatolik ($status). Internet aloqasini tekshiring.';
    }
  }
}
