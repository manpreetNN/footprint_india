import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:serverpod/serverpod.dart';

class GnaniVoiceService {
  GnaniVoiceService({http.Client? client}) : _client = client ?? http.Client();

  static const _defaultTtsUrl = 'https://api.vachana.ai/api/v1/tts/inference';
  static const _defaultSttUrl = 'https://api.vachana.ai/stt/v3';

  final http.Client _client;

  Future<({String? base64, String? mimeType})> synthesizeStoryAudio(
    Session session, {
    required String text,
    required String language,
    String? voicePersona,
  }) async {
    final apiKey = _apiKey(session);
    final endpoint = _endpoint(
      session.passwords['gnaniTtsUrl'],
      _defaultTtsUrl,
      'gnaniTtsUrl',
    );
    final uri = Uri.parse(endpoint);
    final requestText = _prepareNarrationText(text);
    if (requestText.isEmpty) {
      throw StateError('Story narration text is empty after cleanup.');
    }

    for (var attempt = 0; attempt < 2; attempt++) {
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'X-API-Key-ID': apiKey,
            },
            body: jsonEncode({
              'model': 'timbre-v3.0',
              'voice': _voiceName(voicePersona),
              'text': requestText,
              'language': _languageCode(language),
              'audio_config': {
                'container': 'mp3',
                'sample_rate': 24000,
                'bitrate': '128k',
              },
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        if (response.bodyBytes.isEmpty) {
          session.log(
            'Gnani TTS returned an empty audio response.',
            level: LogLevel.warning,
          );
          return (base64: null, mimeType: null);
        }
        final contentType = response.headers['content-type']
            ?.split(';')
            .first
            .trim();
        return (
          base64: base64Encode(response.bodyBytes),
          mimeType: contentType != null && contentType.startsWith('audio/')
              ? contentType
              : 'audio/mpeg',
        );
      }

      final summary = _providerErrorSummary(
        response,
        apiKey,
        requestTextLength: requestText.runes.length,
      );
      _logProviderError(session, 'TTS', summary);
      if (attempt == 0 && const {500, 502, 503}.contains(response.statusCode)) {
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        continue;
      }
      throw StateError('Gnani TTS request failed: $summary');
    }

    throw StateError('Gnani TTS request failed after retry.');
  }

  Future<String?> transcribeVoice(
    Session session, {
    required String audioBase64,
    required String mimeType,
    String? languageHint,
  }) async {
    final apiKey = _apiKey(session);
    final audioBytes = base64Decode(audioBase64);
    if (audioBytes.isEmpty) {
      throw StateError(
        'Audio recording is empty. Record audio before transcribing.',
      );
    }
    final audioFormat = _audioFormatForMime(mimeType);
    final endpoint = _endpoint(
      session.passwords['gnaniSttUrl'],
      _defaultSttUrl,
      'gnaniSttUrl',
    );
    final request = http.MultipartRequest('POST', Uri.parse(endpoint))
      ..headers['X-API-Key-ID'] = apiKey
      ..fields['model'] = 'prisma-v3.0'
      ..fields['language_code'] = 'indic-auto'
      ..files.add(
        http.MultipartFile.fromBytes(
          'audio_file',
          audioBytes,
          filename: 'recording.${audioFormat.extension}',
          contentType: audioFormat.mediaType,
        ),
      );
    final streamedResponse = await _client
        .send(request)
        .timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode != 200) {
      final summary = _providerErrorSummary(response, apiKey);
      _logProviderError(session, 'STT', summary);
      throw StateError(
        'Gnani STT request failed: $summary',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw StateError('Gnani STT returned an invalid JSON response.');
    }
    if (decoded['success'] != true) {
      final summary = _providerErrorSummary(response, apiKey);
      _logProviderError(session, 'STT', summary);
      throw StateError('Gnani STT did not report success: $summary');
    }

    final transcript = decoded['transcript'];
    if (transcript is! String) {
      throw StateError('Gnani STT response did not include a transcript.');
    }
    final cleanedTranscript = transcript.trim();
    return cleanedTranscript.isEmpty ? null : cleanedTranscript;
  }

  String _apiKey(Session session) {
    final apiKey = session.passwords['gnaniApiKey'];
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw StateError('Audio provider is not configured for this project.');
    }
    return apiKey.trim();
  }

  String _endpoint(String? configured, String fallback, String name) {
    final value = configured?.trim();
    final endpoint = value == null || value.isEmpty ? fallback : value;
    final uri = Uri.tryParse(endpoint);
    if (uri == null || uri.scheme != 'https') {
      throw StateError('$name must be a valid HTTPS endpoint.');
    }
    return endpoint;
  }

  String _voiceName(String? voicePersona) =>
      voicePersona == 'Avinash' ? 'Avinash' : 'Shivani';

  String _prepareNarrationText(String text) {
    final cleaned = text
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^)]+\)'), r'$1')
        .replaceAll(RegExp(r'(^|\n)\s*[-+]\s+', multiLine: true), ' ')
        .replaceAll(
          RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]'),
          ' ',
        )
        .replaceAll(RegExp(r'[*_`#>~|]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final runes = cleaned.runes.toList();
    if (runes.length <= 1800) return cleaned;

    final limited = String.fromCharCodes(runes.take(1800));
    final sentenceEnds = RegExp(r'[.!?।](?:\s|$)').allMatches(limited);
    final lastSentenceEnd = sentenceEnds.lastOrNull;
    if (lastSentenceEnd != null) {
      return limited.substring(0, lastSentenceEnd.end).trim();
    }
    final lastWordBoundary = limited.lastIndexOf(RegExp(r'\s'));
    return limited
        .substring(0, lastWordBoundary < 1 ? limited.length : lastWordBoundary)
        .trim();
  }

  ({String extension, MediaType mediaType}) _audioFormatForMime(
    String mimeType,
  ) {
    final normalizedMimeType = mimeType.split(';').first.trim().toLowerCase();
    return switch (normalizedMimeType) {
      'audio/wav' || 'audio/wave' || 'audio/x-wav' => (
        extension: 'wav',
        mediaType: MediaType('audio', 'wav'),
      ),
      'audio/mpeg' || 'audio/mp3' => (
        extension: 'mp3',
        mediaType: MediaType('audio', 'mpeg'),
      ),
      'audio/ogg' => (
        extension: 'ogg',
        mediaType: MediaType('audio', 'ogg'),
      ),
      'audio/flac' || 'audio/x-flac' => (
        extension: 'flac',
        mediaType: MediaType('audio', 'flac'),
      ),
      'audio/aac' => (
        extension: 'aac',
        mediaType: MediaType('audio', 'aac'),
      ),
      'audio/mp4' || 'audio/m4a' || 'audio/x-m4a' => (
        extension: 'm4a',
        mediaType: MediaType('audio', 'mp4'),
      ),
      _ => throw StateError(
        'Unsupported Gnani STT audio type "$mimeType". '
        'Use WAV, MP3, OGG, FLAC, AAC, or M4A audio.',
      ),
    };
  }

  String _providerErrorSummary(
    http.Response response,
    String apiKey, {
    int? requestTextLength,
  }) {
    var body = response.body.replaceAll(apiKey, '[redacted]');
    if (body.length > 500) body = '${body.substring(0, 497)}...';
    return 'HTTP ${response.statusCode}'
        '${requestTextLength == null ? '' : '; request text length: $requestTextLength'}'
        '; response body: $body';
  }

  void _logProviderError(Session session, String operation, String summary) {
    session.log(
      'Gnani $operation returned $summary',
      level: LogLevel.warning,
    );
  }

  String _languageCode(String language) => switch (language.toLowerCase()) {
    'hindi' => 'hi-IN',
    'bengali' => 'bn-IN',
    'gujarati' => 'gu-IN',
    'kannada' => 'kn-IN',
    'malayalam' => 'ml-IN',
    'marathi' => 'mr-IN',
    'punjabi' => 'pa-IN',
    'tamil' => 'ta-IN',
    'telugu' => 'te-IN',
    'en-in' => 'en-IN',
    'hi-in' => 'hi-IN',
    'ta-in' => 'ta-IN',
    'te-in' => 'te-IN',
    'kn-in' => 'kn-IN',
    'ml-in' => 'ml-IN',
    'mr-in' => 'mr-IN',
    'pa-in' => 'pa-IN',
    'bn-in' => 'bn-IN',
    'gu-in' => 'gu-IN',
    'auto' => 'auto',
    _ => 'en-IN',
  };
}
