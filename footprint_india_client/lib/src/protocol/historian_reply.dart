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
import 'package:footprint_india_client/src/protocol/protocol.dart' as _ilszqavq;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class HistorianReply
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  HistorianReply._({
    required this.answer,
    required this.suggestedFollowUps,
    this.audioBase64,
    this.audioMimeType,
  });

  factory HistorianReply({
    required String answer,
    required List<String> suggestedFollowUps,
    String? audioBase64,
    String? audioMimeType,
  }) = _HistorianReplyImpl;

  factory HistorianReply.fromJson(Map<String, dynamic> jsonSerialization) {
    return HistorianReply(
      answer: jsonSerialization['answer'] as String,
      suggestedFollowUps: _ilszqavq.Protocol().deserialize<List<String>>(
        jsonSerialization['suggestedFollowUps'],
      ),
      audioBase64: jsonSerialization['audioBase64'] as String?,
      audioMimeType: jsonSerialization['audioMimeType'] as String?,
    );
  }

  String answer;

  List<String> suggestedFollowUps;

  String? audioBase64;

  String? audioMimeType;

  /// Returns a shallow copy of this [HistorianReply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  HistorianReply copyWith({
    String? answer,
    List<String>? suggestedFollowUps,
    String? audioBase64,
    String? audioMimeType,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HistorianReply',
      'answer': answer,
      'suggestedFollowUps': suggestedFollowUps.toJson(),
      if (audioBase64 != null) 'audioBase64': audioBase64,
      if (audioMimeType != null) 'audioMimeType': audioMimeType,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'HistorianReply',
      'answer': answer,
      'suggestedFollowUps': suggestedFollowUps.toJson(),
      if (audioBase64 != null) 'audioBase64': audioBase64,
      if (audioMimeType != null) 'audioMimeType': audioMimeType,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HistorianReplyImpl extends HistorianReply {
  _HistorianReplyImpl({
    required String answer,
    required List<String> suggestedFollowUps,
    String? audioBase64,
    String? audioMimeType,
  }) : super._(
         answer: answer,
         suggestedFollowUps: suggestedFollowUps,
         audioBase64: audioBase64,
         audioMimeType: audioMimeType,
       );

  /// Returns a shallow copy of this [HistorianReply]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  HistorianReply copyWith({
    String? answer,
    List<String>? suggestedFollowUps,
    Object? audioBase64 = _Undefined,
    Object? audioMimeType = _Undefined,
  }) {
    return HistorianReply(
      answer: answer ?? this.answer,
      suggestedFollowUps:
          suggestedFollowUps ??
          this.suggestedFollowUps.map((e0) => e0).toList(),
      audioBase64: audioBase64 is String? ? audioBase64 : this.audioBase64,
      audioMimeType: audioMimeType is String?
          ? audioMimeType
          : this.audioMimeType,
    );
  }
}
