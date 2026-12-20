import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

typedef WikipediaArticle = ({String title, String extract, String url});

class WikipediaService {
  WikipediaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<WikipediaArticle?> fetchArticle(
    Session session,
    String placeName,
  ) async {
    try {
      final response = await _client
          .get(
            Uri.https('en.wikipedia.org', '/w/api.php', {
              'action': 'query',
              'generator': 'search',
              'gsrsearch': placeName,
              'gsrnamespace': '0',
              'gsrlimit': '1',
              'prop': 'extracts|info',
              'explaintext': '1',
              'exchars': '10000',
              'inprop': 'url',
              'redirects': '1',
              'format': 'json',
            }),
            headers: const {
              'User-Agent': 'FootprintIndia/1.0 (heritage discovery app)',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        session.log(
          'Wikipedia article search returned HTTP ${response.statusCode}.',
          level: LogLevel.warning,
        );
        return null;
      }

      final decoded = jsonDecode(response.body);
      final query = decoded is Map<String, dynamic> ? decoded['query'] : null;
      final pages = query is Map<String, dynamic> ? query['pages'] : null;
      if (pages is! Map<String, dynamic> || pages.isEmpty) return null;
      final page = pages.values.first;
      if (page is! Map<String, dynamic>) return null;
      final title = page['title'];
      final extract = page['extract'];
      final url = page['fullurl'];
      if (title is! String || extract is! String || extract.trim().isEmpty) {
        return null;
      }
      return (
        title: title,
        extract: extract.trim(),
        url: url is String ? url : '',
      );
    } on Exception catch (error, stackTrace) {
      session.log(
        'Wikipedia article lookup failed.',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<List<String>> searchTitles(Session session, String query) async {
    try {
      final response = await _client
          .get(
            Uri.https('en.wikipedia.org', '/w/api.php', {
              'action': 'opensearch',
              'search': query,
              'limit': '7',
              'namespace': '0',
              'format': 'json',
            }),
            headers: const {
              'User-Agent': 'FootprintIndia/1.0 (heritage discovery app)',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        session.log(
          'Wikipedia place suggestions returned HTTP ${response.statusCode}.',
          level: LogLevel.warning,
        );
        return const [];
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List || decoded.length < 2 || decoded[1] is! List) {
        return const [];
      }
      return (decoded[1] as List).whereType<String>().toList();
    } on Exception catch (error, stackTrace) {
      session.log(
        'Wikipedia place suggestions failed.',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }
}
