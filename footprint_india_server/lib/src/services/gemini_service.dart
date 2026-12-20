import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

class GeminiService {
  GeminiService({http.Client? client}) : _client = client ?? http.Client();

  static const _models = ['gemini-3.5-flash-lite', 'gemini-4-hydrogen'];
  final http.Client _client;

  bool isConfigured(Session session) {
    final apiKey = session.passwords['geminiApiKey']?.trim();
    return apiKey != null && apiKey.isNotEmpty;
  }

  Future<Map<String, dynamic>?> generateReport(
    Session session, {
    required String placeName,
    required String region,
    required String language,
    required String sourceContext,
  }) async {
    final apiKey = session.passwords['geminiApiKey']?.trim();
    if (apiKey == null || apiKey.isEmpty) return null;

    final prompt =
        '''
Create a detailed, respectful cultural heritage guide for "$placeName" in "$region". Write every value in $language. Use the supplied reference text as the factual basis; do not add unsupported dates, distances, events, or claims. Explain the place's setting, historical layers, architecture, cultural significance, and present-day life in clear, engaging detail. If the source does not establish a fact, say it is not established by the source. Return only valid JSON with this shape:
{
  "normalizedName": "display name",
  "stateOrRegion": "state and region",
  "readingTimeMinutes": 8,
  "quickFacts": [{"label":"Era / Origin","value":"...","iconKey":"history"}],
  "storyChapters": [{"title":"...","body":"...","pullQuote":"..."}],
  "timeline": [{"era":"...","title":"...","detail":"..."}],
  "hiddenGems": {"secrets":["...","..."],"localFlavor":"...","visitorTips":["...","..."]},
  "nearbyPlaces": [{"name":"...","distance":"...","travelTime":"...","category":"...","summary":"...","photoUrl":""}]
}
Use exactly five quick facts (Era / Origin, State & Region, Famous For, Cultural Identity, Best Time to Visit), 5 substantial story chapters (roughly 120–180 words each), up to 4 timeline entries, 2 secrets, 2 visitor tips, and up to 4 nearby places. Only include timeline entries and nearby places supported by the reference. If a detail is uncertain, say so plainly rather than guessing.

Reference text:
$sourceContext
''';

    for (final model in _models) {
      try {
        final response = await _client
            .post(
              Uri.https(
                'generativelanguage.googleapis.com',
                '/v1beta/models/$model:generateContent',
              ),
              headers: {
                'content-type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: jsonEncode({
                'contents': [
                  {
                    'role': 'user',
                    'parts': [
                      {'text': prompt},
                    ],
                  },
                ],
                'generationConfig': {
                  'responseMimeType': 'application/json',
                  'temperature': 0.4,
                },
              }),
            )
            .timeout(const Duration(seconds: 35));
        if (response.statusCode != 200) {
          _logApiError(session, model, response);
          if (_shouldTryFallback(response.statusCode)) {
            continue;
          }
          return null;
        }
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse is! Map<String, dynamic>) return null;
        final candidates = decodedResponse['candidates'] as List?;
        final content = candidates?.firstOrNull as Map<String, dynamic>?;
        final parts = content?['content'] as Map<String, dynamic>?;
        final firstPart = (parts?['parts'] as List?)?.firstOrNull;
        final text = firstPart is Map<String, dynamic>
            ? firstPart['text']
            : null;
        if (text is! String || text.isEmpty) return null;
        final decoded = jsonDecode(text);
        return decoded is Map<String, dynamic> ? decoded : null;
      } on FormatException catch (error, stackTrace) {
        session.log(
          'Gemini returned invalid structured content.',
          level: LogLevel.warning,
          exception: error,
          stackTrace: stackTrace,
        );
        return null;
      } on Exception catch (error, stackTrace) {
        session.log(
          'Gemini request failed.',
          level: LogLevel.warning,
          exception: error,
          stackTrace: stackTrace,
        );
        if (model == _models.last) return null;
      }
    }
    return null;
  }

  Future<String?> askHistorian(
    Session session, {
    required String context,
    required String question,
    required String language,
  }) async {
    final apiKey = session.passwords['geminiApiKey']?.trim();
    if (apiKey == null || apiKey.isEmpty) return null;

    GeminiApiException? lastApiError;
    for (final model in _models) {
      try {
        final response = await _client
            .post(
              Uri.https(
                'generativelanguage.googleapis.com',
                '/v1beta/models/$model:generateContent',
              ),
              headers: {
                'content-type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: jsonEncode({
                'contents': [
                  {
                    'role': 'user',
                    'parts': [
                      {
                        'text':
                            'Answer in $language. Use the place context and reference only. Clearly distinguish facts in the context from anything it does not establish. Do not invent historical facts.\n\nContext:\n$context\n\nQuestion:\n$question',
                      },
                    ],
                  },
                ],
              }),
            )
            .timeout(const Duration(seconds: 30));
        if (response.statusCode != 200) {
          _logApiError(session, model, response, operation: 'Historian');
          final apiError = GeminiApiException(
            statusCode: response.statusCode,
            message: _errorMessage(response.body, apiKey),
          );
          if (_shouldTryFallback(response.statusCode)) {
            lastApiError = apiError;
            continue;
          }
          throw apiError;
        }
        final decodedResponse = jsonDecode(response.body);
        if (decodedResponse is! Map<String, dynamic>) return null;
        final candidates = decodedResponse['candidates'] as List?;
        final content = candidates?.firstOrNull as Map<String, dynamic>?;
        final responseContent = content?['content'] as Map<String, dynamic>?;
        final part = (responseContent?['parts'] as List?)?.firstOrNull;
        return part is Map<String, dynamic> && part['text'] is String
            ? part['text'] as String
            : null;
      } on GeminiApiException {
        rethrow;
      } on Exception catch (error, stackTrace) {
        session.log(
          'Gemini Historian request failed.',
          level: LogLevel.warning,
          exception: error,
          stackTrace: stackTrace,
        );
        if (model == _models.last) {
          throw GeminiApiException(
            message: 'The request could not be completed.',
          );
        }
      }
    }
    if (lastApiError != null) throw lastApiError;
    throw GeminiApiException(message: 'The request could not be completed.');
  }

  bool _shouldTryFallback(int statusCode) =>
      statusCode == 404 || statusCode == 503;

  void _logApiError(
    Session session,
    String model,
    http.Response response, {
    String operation = 'story generation',
  }) {
    session.log(
      'Gemini $operation using $model returned HTTP ${response.statusCode}: '
      '${_errorMessage(response.body, session.passwords['geminiApiKey'] ?? '')}',
      level: LogLevel.warning,
    );
  }

  String _errorMessage(String body, String apiKey) {
    try {
      final decoded = jsonDecode(body);
      final error = decoded is Map<String, dynamic> ? decoded['error'] : null;
      final message = error is Map<String, dynamic> ? error['message'] : null;
      if (message is String && message.isNotEmpty) {
        return apiKey.isEmpty
            ? message
            : message.replaceAll(apiKey, '[redacted]');
      }
    } on FormatException {
      // Some provider errors are not JSON; do not log arbitrary response bodies.
    }
    return 'No provider error message was returned.';
  }
}

class GeminiApiException implements Exception {
  const GeminiApiException({this.statusCode, required this.message});

  final int? statusCode;
  final String message;

  @override
  String toString() => statusCode == null
      ? message
      : 'Gemini returned HTTP $statusCode: $message';
}
