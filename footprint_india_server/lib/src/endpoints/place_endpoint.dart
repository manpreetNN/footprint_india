import 'dart:convert';
import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/gemini_service.dart';
import '../services/geo_service.dart';
import '../services/gnani_voice_service.dart';
import '../services/photo_service.dart';
import '../services/wikipedia_service.dart';

class PlaceEndpoint extends Endpoint {
  final _geo = GeoService();
  final _photos = PhotoService();
  final _gemini = GeminiService();
  final _voice = GnaniVoiceService();
  final _wikipedia = WikipediaService();

  Future<List<String>> searchPlaces(Session session, String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return Future.value(const []);
    return _wikipedia.searchTitles(session, trimmed);
  }

  Future<PlaceReport> exploreLocation(
    Session session,
    String? placeName,
    String language,
    String ownerId,
  ) async {
    final requestedName = placeName?.trim();
    if (requestedName == null || requestedName.isEmpty) {
      throw ArgumentError('A place name or current location is required.');
    }
    return _exploreReport(
      session,
      requestedName: requestedName,
      detectedRegion: '',
      language: language,
      ownerId: ownerId,
    );
  }

  Future<PlaceReport> exploreCoordinates(
    Session session,
    double latitude,
    double longitude,
    String language,
    String ownerId,
  ) async {
    final region = await _geo.resolveCoordinates(
      session,
      latitude: latitude,
      longitude: longitude,
    );
    if (region == null) {
      throw StateError(
        'Could not determine a nearby place from your location.',
      );
    }
    return _exploreReport(
      session,
      requestedName: region,
      detectedRegion: region,
      language: language,
      ownerId: ownerId,
    );
  }

  Future<PlaceReport> _exploreReport(
    Session session, {
    required String requestedName,
    required String detectedRegion,
    required String language,
    required String ownerId,
  }) async {
    final query = _normalizeQuery(requestedName);
    final selectedLanguage = _supportedLanguages.contains(language)
        ? language
        : 'English';

    var report = await PlaceReport.db.findFirstRow(
      session,
      where: (t) =>
          t.placeQuery.equals(query) & t.language.equals(selectedLanguage),
    );
    if (report != null && _isLegacyFallback(report)) {
      report = await _createReport(
        session,
        query: query,
        requestedName: requestedName,
        detectedRegion: detectedRegion,
        language: selectedLanguage,
        existingReport: report,
      );
    } else {
      report ??= await _createReport(
        session,
        query: query,
        requestedName: requestedName,
        detectedRegion: detectedRegion,
        language: selectedLanguage,
      );
    }

    final resolvedOwner = session.authenticated?.userIdentifier ?? ownerId;
    if (report.id != null) {
      await _upsertLog(session, report, resolvedOwner);
    }
    return report;
  }

  Future<List<UserLog>> getUserLogs(
    Session session,
    String ownerId,
    bool bookmarkedOnly,
  ) async {
    final resolvedOwner = session.authenticated?.userIdentifier ?? ownerId;
    return UserLog.db.find(
      session,
      where: (t) => bookmarkedOnly
          ? t.ownerId.equals(resolvedOwner) & t.isBookmarked.equals(true)
          : t.ownerId.equals(resolvedOwner),
      orderBy: (t) => t.viewedAt.desc(),
      limit: 500,
    );
  }

  Future<PlaceReport?> getReportById(Session session, int reportId) {
    return PlaceReport.db.findById(session, reportId);
  }

  Future<UserLog?> toggleBookmark(
    Session session,
    String ownerId,
    int placeReportId,
  ) async {
    final resolvedOwner = session.authenticated?.userIdentifier ?? ownerId;
    final log = await UserLog.db.findFirstRow(
      session,
      where: (t) =>
          t.ownerId.equals(resolvedOwner) &
          t.placeReportId.equals(placeReportId),
    );
    if (log == null) return null;
    log.isBookmarked = !log.isBookmarked;
    return UserLog.db.updateRow(session, log);
  }

  Future<UserLog?> updateTravelNote(
    Session session,
    String ownerId,
    int placeReportId,
    String note,
  ) async {
    final resolvedOwner = session.authenticated?.userIdentifier ?? ownerId;
    final log = await UserLog.db.findFirstRow(
      session,
      where: (t) =>
          t.ownerId.equals(resolvedOwner) &
          t.placeReportId.equals(placeReportId),
    );
    if (log == null) return null;
    log.personalNote = note.trim().isEmpty ? null : note.trim();
    return UserLog.db.updateRow(session, log);
  }

  Future<bool> deleteUserLog(
    Session session,
    String ownerId,
    int logId,
  ) async {
    final resolvedOwner = session.authenticated?.userIdentifier ?? ownerId;
    final log = await UserLog.db.findFirstRow(
      session,
      where: (t) => t.id.equals(logId) & t.ownerId.equals(resolvedOwner),
    );
    if (log == null) return false;
    await UserLog.db.deleteRow(session, log);
    return true;
  }

  Future<void> clearUserLogs(Session session, String ownerId) async {
    final resolvedOwner = session.authenticated?.userIdentifier ?? ownerId;
    final logs = await UserLog.db.find(
      session,
      where: (t) => t.ownerId.equals(resolvedOwner),
    );
    for (final log in logs) {
      await UserLog.db.deleteRow(session, log);
    }
  }

  Future<List<String>> getExploredStates(
    Session session,
    String ownerId,
  ) async {
    final logs = await getUserLogs(session, ownerId, false);
    return logs.map((log) => log.stateOrRegion).toSet().toList()..sort();
  }

  Future<HistorianReply> askHistorian(
    Session session,
    int reportId,
    String question,
    String language,
    bool includeAudio,
  ) async {
    final report = await PlaceReport.db.findById(session, reportId);
    if (report == null) {
      return HistorianReply(
        answer:
            'I could not find that place report. Please reopen the place and try again.',
        suggestedFollowUps: const [],
      );
    }

    if (!_gemini.isConfigured(session)) {
      return HistorianReply(
        answer:
            'The Historian needs a Gemini API key to answer questions. The place story is still available from public reference material.',
        suggestedFollowUps: const [
          'What should I notice first?',
          'How can I visit respectfully?',
          'What local craft should I look for?',
        ],
      );
    }

    String? answer;
    try {
      answer = await _gemini.askHistorian(
        session,
        context: _reportContext(report),
        question: question.trim(),
        language: language,
      );
    } on GeminiApiException catch (error) {
      return HistorianReply(
        answer: error.statusCode == null
            ? 'The Historian could not reach Gemini. Please try again shortly.'
            : 'Gemini returned HTTP ${error.statusCode}. Please try again shortly; the place report is still available.',
        suggestedFollowUps: const [],
      );
    }
    if (answer == null) {
      return HistorianReply(
        answer: 'Gemini did not return an answer. Please try again.',
        suggestedFollowUps: const [],
      );
    }

    String? audioBase64;
    String? audioMimeType;
    if (includeAudio) {
      final audio = await _voice.synthesizeStoryAudio(
        session,
        text: answer,
        language: language,
      );
      audioBase64 = audio.base64;
      audioMimeType = audio.mimeType;
    }
    return HistorianReply(
      answer: answer,
      suggestedFollowUps: const [
        'Tell me more about its origins',
        'What is a local story from here?',
        'How should I plan my visit?',
      ],
      audioBase64: audioBase64,
      audioMimeType: audioMimeType,
    );
  }

  Future<PlaceReport> generateOrGetAudio(
    Session session,
    int reportId,
    String? voicePersona,
  ) async {
    final report = await PlaceReport.db.findById(session, reportId);
    if (report == null) {
      throw StateError('Place report $reportId was not found.');
    }
    if (report.audioBase64 != null) return report;

    final chapters = _decodeList(report.storyChaptersJson);
    final narration = chapters
        .whereType<Map<String, dynamic>>()
        .map((chapter) => '${chapter['title'] ?? ''}. ${chapter['body'] ?? ''}')
        .join('\n\n');
    final audio = await _voice.synthesizeStoryAudio(
      session,
      text: narration,
      language: report.language,
      voicePersona: voicePersona,
    );
    if (audio.base64 == null) return report;

    report.audioBase64 = audio.base64;
    report.audioMimeType = audio.mimeType;
    report.audioVoiceName = voicePersona ?? 'Warm Storyteller';
    return PlaceReport.db.updateRow(session, report);
  }

  Future<String?> transcribeSearchVoice(
    Session session,
    String audioBase64,
    String mimeType,
    String? languageHint,
  ) {
    return _voice.transcribeVoice(
      session,
      audioBase64: audioBase64,
      mimeType: mimeType,
      languageHint: languageHint,
    );
  }

  Future<PlaceReport> _createReport(
    Session session, {
    required String query,
    required String requestedName,
    required String detectedRegion,
    required String language,
    PlaceReport? existingReport,
  }) async {
    final article = await _wikipedia.fetchArticle(session, requestedName);
    final generated = await _gemini.generateReport(
      session,
      placeName: requestedName,
      region: detectedRegion,
      language: language,
      sourceContext: article?.extract ?? '',
    );
    final content =
        generated ??
        (article == null
            ? _fallbackContent(requestedName, detectedRegion)
            : _articleContent(article, detectedRegion));
    final hasVerifiedSource = generated != null || article != null;
    final displayName = _stringValue(
      content['normalizedName'],
      article?.title ?? requestedName,
    );
    final state = _stringValue(
      content['stateOrRegion'],
      detectedRegion.isEmpty ? 'India' : detectedRegion,
    );
    final photoResults = await _photos.fetchPhotos(session, displayName);
    final photos = photoResults
        .map(
          (photo) => {
            'url': photo.url,
            'caption': photo.caption,
            'source': photo.source,
          },
        )
        .toList();
    final nearby = _normalizeNearby(content['nearbyPlaces']);
    for (final item in nearby) {
      if (item['photoUrl'] == null || (item['photoUrl'] as String).isEmpty) {
        item['photoUrl'] =
            await _photos.fetchSingleThumbnail(
              session,
              item['name'] as String,
            ) ??
            '';
      }
    }

    final report = PlaceReport(
      placeQuery: query,
      normalizedName: displayName,
      stateOrRegion: state,
      language: language,
      photosJson: jsonEncode(photos),
      quickFactsJson: jsonEncode(_normalizeFacts(content['quickFacts'])),
      storyChaptersJson: jsonEncode(
        _normalizeChapters(content['storyChapters']),
      ),
      readingTimeMinutes: _intValue(content['readingTimeMinutes'], 6),
      timelineJson: jsonEncode(_normalizeTimeline(content['timeline'])),
      hiddenGemsJson: jsonEncode(_normalizeGems(content['hiddenGems'])),
      nearbyPlacesJson: jsonEncode(nearby),
    );

    if (existingReport != null && hasVerifiedSource) {
      report.id = existingReport.id;
      report.createdAt = existingReport.createdAt;
      return PlaceReport.db.updateRow(session, report);
    }
    if (hasVerifiedSource) return PlaceReport.db.insertRow(session, report);
    return report;
  }

  bool _isLegacyFallback(PlaceReport report) =>
      report.storyChaptersJson.contains(
        'until a verified storytelling provider is configured',
      );

  Map<String, dynamic> _articleContent(
    WikipediaArticle article,
    String detectedRegion,
  ) {
    final words = article.extract.split(RegExp(r'\s+'));
    final chapterCount = min(5, max(1, (words.length / 120).ceil()));
    final chapters = List.generate(chapterCount, (index) {
      final start = index * words.length ~/ chapterCount;
      final end = (index + 1) * words.length ~/ chapterCount;
      return {
        'title': 'Reference account — part ${index + 1}',
        'body': words.sublist(start, end).join(' '),
        'pullQuote': index == 0
            ? 'Source: Wikipedia — “${article.title}” (${article.url})'
            : '',
      };
    });
    final excerpt = words.take(24).join(' ');
    return {
      'normalizedName': article.title,
      'stateOrRegion': detectedRegion.isEmpty ? 'India' : detectedRegion,
      'readingTimeMinutes': max(4, (words.length / 200).ceil()),
      'quickFacts': [
        {
          'label': 'Era / Origin',
          'value': 'See the detailed source-based account below.',
          'iconKey': 'history',
        },
        {
          'label': 'State & Region',
          'value': detectedRegion.isEmpty ? 'India' : detectedRegion,
          'iconKey': 'place',
        },
        {'label': 'Famous For', 'value': excerpt, 'iconKey': 'star'},
        {
          'label': 'Cultural Identity',
          'value': 'Described in the source-based story below.',
          'iconKey': 'culture',
        },
        {
          'label': 'Best Time to Visit',
          'value':
              'Check local weather, opening information, and festival dates before travelling.',
          'iconKey': 'calendar',
        },
      ],
      'storyChapters': chapters,
      'timeline': const [],
      'hiddenGems': {
        'secrets': const [],
        'localFlavor': '',
        'visitorTips': const [
          'Check current site access and conservation guidance before visiting.',
          'Ask permission before photographing residents or ceremonies.',
        ],
      },
      'nearbyPlaces': const [],
    };
  }

  Future<void> _upsertLog(
    Session session,
    PlaceReport report,
    String ownerId,
  ) async {
    final row = await UserLog.db.findFirstRow(
      session,
      where: (t) =>
          t.ownerId.equals(ownerId) & t.placeReportId.equals(report.id!),
    );
    if (row == null) {
      await UserLog.db.insertRow(
        session,
        UserLog(
          ownerId: ownerId,
          placeReportId: report.id!,
          placeName: report.normalizedName,
          stateOrRegion: report.stateOrRegion,
          language: report.language,
          coverPhotoUrl: _firstPhotoUrl(report.photosJson),
          viewedAt: DateTime.now(),
        ),
      );
    } else {
      row.viewedAt = DateTime.now();
      await UserLog.db.updateRow(session, row);
    }
  }

  String _normalizeQuery(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  String _firstPhotoUrl(String photosJson) {
    final photos = _decodeList(photosJson);
    final first = photos.firstOrNull;
    return first is Map<String, dynamic> && first['url'] is String
        ? first['url'] as String
        : '';
  }

  String _reportContext(PlaceReport report) =>
      '''
Place: ${report.normalizedName}
Region: ${report.stateOrRegion}
Facts: ${report.quickFactsJson}
Story: ${report.storyChaptersJson}
Timeline: ${report.timelineJson}
Local tips: ${report.hiddenGemsJson}
''';

  List<dynamic> _decodeList(String value) {
    final decoded = jsonDecode(value);
    return decoded is List ? decoded : const [];
  }

  List<Map<String, dynamic>> _normalizeFacts(dynamic value) {
    final facts = value is List
        ? value.whereType<Map<String, dynamic>>().take(5).toList()
        : <Map<String, dynamic>>[];
    return facts;
  }

  List<Map<String, dynamic>> _normalizeChapters(dynamic value) {
    final chapters = value is List
        ? value.whereType<Map<String, dynamic>>().take(5).toList()
        : <Map<String, dynamic>>[];
    return chapters;
  }

  List<Map<String, dynamic>> _normalizeTimeline(dynamic value) {
    final entries = value is List
        ? value.whereType<Map<String, dynamic>>().take(5).toList()
        : <Map<String, dynamic>>[];
    return entries;
  }

  Map<String, dynamic> _normalizeGems(dynamic value) =>
      value is Map<String, dynamic>
      ? value
      : {'secrets': [], 'localFlavor': '', 'visitorTips': []};

  List<Map<String, dynamic>> _normalizeNearby(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map<String, dynamic>>()
        .take(5)
        .map(
          (item) => {
            'name': _stringValue(item['name'], ''),
            'distance': _stringValue(item['distance'], ''),
            'travelTime': _stringValue(item['travelTime'], ''),
            'category': _stringValue(item['category'], 'Heritage'),
            'summary': _stringValue(item['summary'], ''),
            'photoUrl': _stringValue(item['photoUrl'], ''),
          },
        )
        .toList();
  }

  String _stringValue(dynamic value, String fallback) =>
      value is String && value.isNotEmpty ? value : fallback;

  int _intValue(dynamic value, int fallback) =>
      value is int && value > 0 ? value : fallback;
}

const _supportedLanguages = {
  'English',
  'Hindi',
  'Bengali',
  'Gujarati',
  'Kannada',
  'Malayalam',
  'Marathi',
  'Punjabi',
  'Tamil',
  'Telugu',
};

Map<String, dynamic> _fallbackContent(String name, String region) {
  final isHampi = name.toLowerCase().contains('hampi');
  final isJaipur = name.toLowerCase().contains('jaipur');
  final isVaranasi = name.toLowerCase().contains('varanasi');
  final place = isHampi
      ? 'Hampi'
      : isJaipur
      ? 'Jaipur'
      : isVaranasi
      ? 'Varanasi'
      : name;
  final state = isHampi
      ? 'Karnataka'
      : isJaipur
      ? 'Rajasthan'
      : isVaranasi
      ? 'Uttar Pradesh'
      : region.isEmpty
      ? 'India'
      : region;
  final era = isHampi
      ? 'Vijayanagara period'
      : isJaipur
      ? 'Founded in 1727'
      : isVaranasi
      ? 'Ancient city; exact origins are uncertain'
      : 'Local history varies; verify with regional sources';
  return {
    'normalizedName': place,
    'stateOrRegion': state,
    'readingTimeMinutes': 4,
    'quickFacts': [
      {'label': 'Era / Origin', 'value': era, 'iconKey': 'history'},
      {'label': 'State & Region', 'value': state, 'iconKey': 'place'},
      {
        'label': 'Famous For',
        'value': isHampi
            ? 'The historic Vijayanagara landscape'
            : isJaipur
            ? 'Planned city, forts and palaces'
            : isVaranasi
            ? 'Riverfront ghats and living traditions'
            : 'Local heritage and cultural traditions',
        'iconKey': 'star',
      },
      {
        'label': 'Cultural Identity',
        'value': isHampi
            ? 'Temple architecture and Deccan heritage'
            : 'Regional architecture, craft and community life',
        'iconKey': 'culture',
      },
      {
        'label': 'Best Time to Visit',
        'value': 'Check local weather and festival calendars before travelling',
        'iconKey': 'calendar',
      },
    ],
    'storyChapters': [
      {
        'title': 'A place shaped by landscape',
        'body': isHampi
            ? 'Hampi’s boulder-strewn terrain frames the remains of the Vijayanagara capital. The setting is part of the heritage: river crossings, rocky ridges and temple precincts make the landscape legible as a historic city.'
            : '$place is best explored through its setting, architecture and living communities. Compare local museum interpretation, conservation guidance and community knowledge to understand its heritage.',
        'pullQuote':
            'Read the place slowly; its landscape is part of its history.',
      },
      {
        'title': 'Layers of history',
        'body': isJaipur
            ? 'Jaipur was established in the eighteenth century as a planned capital. Its urban form, markets and royal architecture reflect political ambition and the practical life of a growing city.'
            : isVaranasi
            ? 'Varanasi is among the region’s longstanding sacred and cultural centres. Its riverfront and neighbourhoods continue to change while sustaining daily practices and pilgrimage.'
            : isHampi
            ? 'The city flourished under Vijayanagara rule and became known for its temples, markets and public works. Its surviving monuments are only part of a broader cultural landscape.'
            : 'Regional histories are complex and should be grounded in local archives, museum interpretation and community knowledge.',
        'pullQuote': '',
      },
      {
        'title': 'Living heritage today',
        'body':
            'Treat historic places as living cultural spaces. Follow posted conservation guidance, support local makers, and ask permission before photographing people.',
        'pullQuote': '',
      },
    ],
    'timeline': [
      {
        'era': 'Historic period',
        'title': 'Local settlements grow',
        'detail':
            'The exact chronology should be checked against regional sources.',
      },
      {
        'era': 'Medieval period',
        'title': 'Regional networks expand',
        'detail': 'Trade, pilgrimage and political life shape the area.',
      },
      {
        'era': 'Modern period',
        'title': 'Heritage conservation develops',
        'detail':
            'Monuments and cultural landscapes receive renewed attention.',
      },
      {
        'era': 'Today',
        'title': 'Living heritage continues',
        'detail': 'Local communities remain central to the place’s identity.',
      },
    ],
    'hiddenGems': {
      'secrets': [
        'Visit early in the day for softer light and a quieter experience.',
        'Ask local guides or museum staff about lesser-known public heritage sites.',
      ],
      'localFlavor':
          'Look for seasonal regional food and locally made crafts; ask vendors about their origins.',
      'visitorTips': [
        'Respect worship spaces and posted photography rules.',
        'Carry drinking water and check opening times before travelling.',
      ],
    },
    'nearbyPlaces': const <Map<String, dynamic>>[],
  };
}
