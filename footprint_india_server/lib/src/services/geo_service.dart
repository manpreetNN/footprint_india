import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

class GeoService {
  static const _cacheLifetime = Duration(hours: 1);
  static final Map<String, ({String region, DateTime cachedAt})> _cache = {};

  Future<String?> resolveCoordinates(
    Session session, {
    required double latitude,
    required double longitude,
  }) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return null;
    }

    final key =
        '${latitude.toStringAsFixed(4)},${longitude.toStringAsFixed(4)}';
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.cachedAt) < _cacheLifetime) {
      return cached.region;
    }

    try {
      final response = await http
          .get(
            Uri.https('nominatim.openstreetmap.org', '/reverse', {
              'lat': latitude.toString(),
              'lon': longitude.toString(),
              'format': 'jsonv2',
              'addressdetails': '1',
              'zoom': '10',
            }),
            headers: const {
              'User-Agent': 'FootprintIndia/1.0 (heritage discovery app)',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        session.log(
          'Reverse geocoding returned HTTP ${response.statusCode}.',
          level: LogLevel.warning,
        );
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, Object?>) return null;
      final address = decoded['address'];
      if (address is! Map<String, Object?>) return null;

      final locality = _firstAddressValue(address, const [
        'city',
        'town',
        'village',
        'municipality',
        'hamlet',
        'suburb',
        'county',
      ]);
      final state = _firstAddressValue(address, const [
        'state',
        'state_district',
      ]);
      if (locality == null && state == null) return null;

      final region = locality != null && state != null && locality != state
          ? '$locality, $state'
          : locality ?? state!;
      _cache[key] = (region: region, cachedAt: DateTime.now());
      return region;
    } catch (error, stackTrace) {
      session.log(
        'Reverse geocoding failed.',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  String? _firstAddressValue(Map<String, Object?> address, List<String> keys) {
    for (final key in keys) {
      final value = address[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }
}
