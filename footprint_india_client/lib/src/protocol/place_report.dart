/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class PlaceReport
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlaceReport._({
    this.id,
    required this.placeQuery,
    required this.normalizedName,
    required this.stateOrRegion,
    required this.language,
    required this.photosJson,
    required this.quickFactsJson,
    required this.storyChaptersJson,
    required this.readingTimeMinutes,
    required this.timelineJson,
    required this.hiddenGemsJson,
    required this.nearbyPlacesJson,
    this.audioBase64,
    this.audioMimeType,
    this.audioVoiceName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory PlaceReport({
    int? id,
    required String placeQuery,
    required String normalizedName,
    required String stateOrRegion,
    required String language,
    required String photosJson,
    required String quickFactsJson,
    required String storyChaptersJson,
    required int readingTimeMinutes,
    required String timelineJson,
    required String hiddenGemsJson,
    required String nearbyPlacesJson,
    String? audioBase64,
    String? audioMimeType,
    String? audioVoiceName,
    DateTime? createdAt,
  }) = _PlaceReportImpl;

  factory PlaceReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlaceReport(
      id: jsonSerialization['id'] as int?,
      placeQuery: jsonSerialization['placeQuery'] as String,
      normalizedName: jsonSerialization['normalizedName'] as String,
      stateOrRegion: jsonSerialization['stateOrRegion'] as String,
      language: jsonSerialization['language'] as String,
      photosJson: jsonSerialization['photosJson'] as String,
      quickFactsJson: jsonSerialization['quickFactsJson'] as String,
      storyChaptersJson: jsonSerialization['storyChaptersJson'] as String,
      readingTimeMinutes: jsonSerialization['readingTimeMinutes'] as int,
      timelineJson: jsonSerialization['timelineJson'] as String,
      hiddenGemsJson: jsonSerialization['hiddenGemsJson'] as String,
      nearbyPlacesJson: jsonSerialization['nearbyPlacesJson'] as String,
      audioBase64: jsonSerialization['audioBase64'] as String?,
      audioMimeType: jsonSerialization['audioMimeType'] as String?,
      audioVoiceName: jsonSerialization['audioVoiceName'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String placeQuery;

  String normalizedName;

  String stateOrRegion;

  String language;

  String photosJson;

  String quickFactsJson;

  String storyChaptersJson;

  int readingTimeMinutes;

  String timelineJson;

  String hiddenGemsJson;

  String nearbyPlacesJson;

  String? audioBase64;

  String? audioMimeType;

  String? audioVoiceName;

  DateTime createdAt;

  /// Returns a shallow copy of this [PlaceReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlaceReport copyWith({
    int? id,
    String? placeQuery,
    String? normalizedName,
    String? stateOrRegion,
    String? language,
    String? photosJson,
    String? quickFactsJson,
    String? storyChaptersJson,
    int? readingTimeMinutes,
    String? timelineJson,
    String? hiddenGemsJson,
    String? nearbyPlacesJson,
    String? audioBase64,
    String? audioMimeType,
    String? audioVoiceName,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlaceReport',
      if (id != null) 'id': id,
      'placeQuery': placeQuery,
      'normalizedName': normalizedName,
      'stateOrRegion': stateOrRegion,
      'language': language,
      'photosJson': photosJson,
      'quickFactsJson': quickFactsJson,
      'storyChaptersJson': storyChaptersJson,
      'readingTimeMinutes': readingTimeMinutes,
      'timelineJson': timelineJson,
      'hiddenGemsJson': hiddenGemsJson,
      'nearbyPlacesJson': nearbyPlacesJson,
      if (audioBase64 != null) 'audioBase64': audioBase64,
      if (audioMimeType != null) 'audioMimeType': audioMimeType,
      if (audioVoiceName != null) 'audioVoiceName': audioVoiceName,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlaceReport',
      if (id != null) 'id': id,
      'placeQuery': placeQuery,
      'normalizedName': normalizedName,
      'stateOrRegion': stateOrRegion,
      'language': language,
      'photosJson': photosJson,
      'quickFactsJson': quickFactsJson,
      'storyChaptersJson': storyChaptersJson,
      'readingTimeMinutes': readingTimeMinutes,
      'timelineJson': timelineJson,
      'hiddenGemsJson': hiddenGemsJson,
      'nearbyPlacesJson': nearbyPlacesJson,
      if (audioBase64 != null) 'audioBase64': audioBase64,
      if (audioMimeType != null) 'audioMimeType': audioMimeType,
      if (audioVoiceName != null) 'audioVoiceName': audioVoiceName,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlaceReportImpl extends PlaceReport {
  _PlaceReportImpl({
    int? id,
    required String placeQuery,
    required String normalizedName,
    required String stateOrRegion,
    required String language,
    required String photosJson,
    required String quickFactsJson,
    required String storyChaptersJson,
    required int readingTimeMinutes,
    required String timelineJson,
    required String hiddenGemsJson,
    required String nearbyPlacesJson,
    String? audioBase64,
    String? audioMimeType,
    String? audioVoiceName,
    DateTime? createdAt,
  }) : super._(
         id: id,
         placeQuery: placeQuery,
         normalizedName: normalizedName,
         stateOrRegion: stateOrRegion,
         language: language,
         photosJson: photosJson,
         quickFactsJson: quickFactsJson,
         storyChaptersJson: storyChaptersJson,
         readingTimeMinutes: readingTimeMinutes,
         timelineJson: timelineJson,
         hiddenGemsJson: hiddenGemsJson,
         nearbyPlacesJson: nearbyPlacesJson,
         audioBase64: audioBase64,
         audioMimeType: audioMimeType,
         audioVoiceName: audioVoiceName,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [PlaceReport]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlaceReport copyWith({
    Object? id = _Undefined,
    String? placeQuery,
    String? normalizedName,
    String? stateOrRegion,
    String? language,
    String? photosJson,
    String? quickFactsJson,
    String? storyChaptersJson,
    int? readingTimeMinutes,
    String? timelineJson,
    String? hiddenGemsJson,
    String? nearbyPlacesJson,
    Object? audioBase64 = _Undefined,
    Object? audioMimeType = _Undefined,
    Object? audioVoiceName = _Undefined,
    DateTime? createdAt,
  }) {
    return PlaceReport(
      id: id is int? ? id : this.id,
      placeQuery: placeQuery ?? this.placeQuery,
      normalizedName: normalizedName ?? this.normalizedName,
      stateOrRegion: stateOrRegion ?? this.stateOrRegion,
      language: language ?? this.language,
      photosJson: photosJson ?? this.photosJson,
      quickFactsJson: quickFactsJson ?? this.quickFactsJson,
      storyChaptersJson: storyChaptersJson ?? this.storyChaptersJson,
      readingTimeMinutes: readingTimeMinutes ?? this.readingTimeMinutes,
      timelineJson: timelineJson ?? this.timelineJson,
      hiddenGemsJson: hiddenGemsJson ?? this.hiddenGemsJson,
      nearbyPlacesJson: nearbyPlacesJson ?? this.nearbyPlacesJson,
      audioBase64: audioBase64 is String? ? audioBase64 : this.audioBase64,
      audioMimeType: audioMimeType is String?
          ? audioMimeType
          : this.audioMimeType,
      audioVoiceName: audioVoiceName is String?
          ? audioVoiceName
          : this.audioVoiceName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
