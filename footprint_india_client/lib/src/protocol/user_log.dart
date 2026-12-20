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

abstract class UserLog
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  UserLog._({
    this.id,
    required this.ownerId,
    required this.placeReportId,
    required this.placeName,
    required this.stateOrRegion,
    required this.language,
    this.coverPhotoUrl,
    bool? isBookmarked,
    this.personalNote,
    DateTime? viewedAt,
  }) : isBookmarked = isBookmarked ?? false,
       viewedAt = viewedAt ?? DateTime.now();

  factory UserLog({
    int? id,
    required String ownerId,
    required int placeReportId,
    required String placeName,
    required String stateOrRegion,
    required String language,
    String? coverPhotoUrl,
    bool? isBookmarked,
    String? personalNote,
    DateTime? viewedAt,
  }) = _UserLogImpl;

  factory UserLog.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserLog(
      id: jsonSerialization['id'] as int?,
      ownerId: jsonSerialization['ownerId'] as String,
      placeReportId: jsonSerialization['placeReportId'] as int,
      placeName: jsonSerialization['placeName'] as String,
      stateOrRegion: jsonSerialization['stateOrRegion'] as String,
      language: jsonSerialization['language'] as String,
      coverPhotoUrl: jsonSerialization['coverPhotoUrl'] as String?,
      isBookmarked: jsonSerialization['isBookmarked'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isBookmarked']),
      personalNote: jsonSerialization['personalNote'] as String?,
      viewedAt: jsonSerialization['viewedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['viewedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String ownerId;

  int placeReportId;

  String placeName;

  String stateOrRegion;

  String language;

  String? coverPhotoUrl;

  bool isBookmarked;

  String? personalNote;

  DateTime viewedAt;

  /// Returns a shallow copy of this [UserLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  UserLog copyWith({
    int? id,
    String? ownerId,
    int? placeReportId,
    String? placeName,
    String? stateOrRegion,
    String? language,
    String? coverPhotoUrl,
    bool? isBookmarked,
    String? personalNote,
    DateTime? viewedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserLog',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'placeReportId': placeReportId,
      'placeName': placeName,
      'stateOrRegion': stateOrRegion,
      'language': language,
      if (coverPhotoUrl != null) 'coverPhotoUrl': coverPhotoUrl,
      'isBookmarked': isBookmarked,
      if (personalNote != null) 'personalNote': personalNote,
      'viewedAt': viewedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserLog',
      if (id != null) 'id': id,
      'ownerId': ownerId,
      'placeReportId': placeReportId,
      'placeName': placeName,
      'stateOrRegion': stateOrRegion,
      'language': language,
      if (coverPhotoUrl != null) 'coverPhotoUrl': coverPhotoUrl,
      'isBookmarked': isBookmarked,
      if (personalNote != null) 'personalNote': personalNote,
      'viewedAt': viewedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserLogImpl extends UserLog {
  _UserLogImpl({
    int? id,
    required String ownerId,
    required int placeReportId,
    required String placeName,
    required String stateOrRegion,
    required String language,
    String? coverPhotoUrl,
    bool? isBookmarked,
    String? personalNote,
    DateTime? viewedAt,
  }) : super._(
         id: id,
         ownerId: ownerId,
         placeReportId: placeReportId,
         placeName: placeName,
         stateOrRegion: stateOrRegion,
         language: language,
         coverPhotoUrl: coverPhotoUrl,
         isBookmarked: isBookmarked,
         personalNote: personalNote,
         viewedAt: viewedAt,
       );

  /// Returns a shallow copy of this [UserLog]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  UserLog copyWith({
    Object? id = _Undefined,
    String? ownerId,
    int? placeReportId,
    String? placeName,
    String? stateOrRegion,
    String? language,
    Object? coverPhotoUrl = _Undefined,
    bool? isBookmarked,
    Object? personalNote = _Undefined,
    DateTime? viewedAt,
  }) {
    return UserLog(
      id: id is int? ? id : this.id,
      ownerId: ownerId ?? this.ownerId,
      placeReportId: placeReportId ?? this.placeReportId,
      placeName: placeName ?? this.placeName,
      stateOrRegion: stateOrRegion ?? this.stateOrRegion,
      language: language ?? this.language,
      coverPhotoUrl: coverPhotoUrl is String?
          ? coverPhotoUrl
          : this.coverPhotoUrl,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      personalNote: personalNote is String? ? personalNote : this.personalNote,
      viewedAt: viewedAt ?? this.viewedAt,
    );
  }
}
