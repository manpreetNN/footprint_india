import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

typedef PhotoInfo = ({
  String url,
  String caption,
  String source,
});

class PhotoService {
  PhotoService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<PhotoInfo>> fetchPhotos(
    Session session,
    String placeName,
  ) async {
    final photos = <PhotoInfo>[];
    final serpKey = session.passwords['serpApiKey'];
    if (serpKey != null && serpKey.isNotEmpty) {
      photos.addAll(await _fetchSerpApi(session, placeName, serpKey));
    }

    final braveKey = session.passwords['braveApiKey'];
    if (photos.length < 3 && braveKey != null && braveKey.isNotEmpty) {
      photos.addAll(await _fetchBrave(session, placeName, braveKey));
    }

    if (photos.length < 4) {
      photos.addAll(await _fetchWikimedia(session, placeName));
    }

    final unique = <String, PhotoInfo>{};
    for (final photo in photos) {
      if (photo.url.startsWith('https://')) unique.putIfAbsent(photo.url, () => photo);
    }
    return unique.values.take(6).toList();
  }

  Future<String?> fetchSingleThumbnail(
    Session session,
    String placeName,
  ) async {
    final photos = await _fetchWikimedia(session, placeName);
    return photos.isEmpty ? null : photos.first.url;
  }

  Future<List<PhotoInfo>> _fetchSerpApi(
    Session session,
    String placeName,
    String apiKey,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.https('serpapi.com', '/search.json', {
              'engine': 'google_images',
              'q': '$placeName India heritage landmark',
              'api_key': apiKey,
              'ijn': '0',
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        session.log(
          'SerpApi image search returned HTTP ${response.statusCode}; trying fallback sources.',
          level: LogLevel.warning,
        );
        return const [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final results = data['images_results'];
      if (results is! List) return const [];
      return results
          .whereType<Map<String, dynamic>>()
          .map((item) {
            final image = item['original'] ?? item['thumbnail'];
            final caption = item['title'];
            final source = item['source'];
            if (image is! String || !image.startsWith('https://')) return null;
            return (
              url: image,
              caption: caption is String ? caption : '$placeName heritage',
              source: source is String ? source : 'Google Images via SerpApi',
            );
          })
          .whereType<PhotoInfo>()
          .take(5)
          .toList();
    } on Exception catch (error, stackTrace) {
      session.log(
        'SerpApi image search failed; trying fallback sources.',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  Future<List<PhotoInfo>> _fetchBrave(
    Session session,
    String placeName,
    String apiKey,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.https('api.search.brave.com', '/res/v1/images/search', {
              'q': '$placeName India heritage landmark',
              'count': '5',
            }),
            headers: {'X-Subscription-Token': apiKey},
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        session.log(
          'Brave image search returned HTTP ${response.statusCode}; using Wikimedia fallback.',
          level: LogLevel.warning,
        );
        return const [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final results = (data['results'] as Map<String, dynamic>?)?['results'];
      if (results is! List) return const [];
      return results
          .whereType<Map<String, dynamic>>()
          .map((item) {
            final properties = item['properties'] as Map<String, dynamic>?;
            final thumbnail = item['thumbnail'] as Map<String, dynamic>?;
            final image = properties?['url'] ?? thumbnail?['src'];
            final title = item['title'];
            final source = item['source'];
            if (image is! String || !image.startsWith('https://')) return null;
            return (
              url: image,
              caption: title is String ? title : '$placeName heritage',
              source: source is String ? source : 'Brave Search',
            );
          })
          .whereType<PhotoInfo>()
          .take(5)
          .toList();
    } on Exception catch (error, stackTrace) {
      session.log(
        'Brave image search failed; using Wikimedia fallback.',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  Future<List<PhotoInfo>> _fetchWikimedia(
    Session session,
    String placeName,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.https('commons.wikimedia.org', '/w/api.php', {
              'action': 'query',
              'generator': 'search',
              'gsrsearch': '$placeName India',
              'gsrnamespace': '6',
              'gsrlimit': '8',
              'prop': 'imageinfo',
              'iiprop': 'url|extmetadata',
              'iiurlwidth': '1280',
              'format': 'json',
            }),
            headers: {'User-Agent': 'FootprintIndia/1.0 (heritage discovery app)'},
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        session.log(
          'Wikimedia Commons returned HTTP ${response.statusCode}.',
          level: LogLevel.warning,
        );
        return const [];
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final pages = (data['query'] as Map<String, dynamic>?)?['pages'];
      if (pages is! Map<String, dynamic>) return const [];
      return pages.values
          .whereType<Map<String, dynamic>>()
          .map((page) {
            final info = (page['imageinfo'] as List?)?.firstOrNull;
            if (info is! Map<String, dynamic>) return null;
            final image = info['thumburl'] ?? info['url'];
            if (image is! String || !image.startsWith('https://')) return null;
            final metadata = info['extmetadata'] as Map<String, dynamic>?;
            final rawCaption = (metadata?['ImageDescription']
                as Map<String, dynamic>?)?['value'];
            final title = page['title'];
            return (
              url: image,
              caption: rawCaption is String && rawCaption.isNotEmpty
                  ? _plainText(rawCaption)
                  : title is String
                      ? title.replaceFirst('File:', '')
                      : '$placeName heritage',
              source: 'Wikimedia Commons',
            );
          })
          .whereType<PhotoInfo>()
          .take(6)
          .toList();
    } on Exception catch (error, stackTrace) {
      session.log(
        'Wikimedia Commons image search failed.',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  String _plainText(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
