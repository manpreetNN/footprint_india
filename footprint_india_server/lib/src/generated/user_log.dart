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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class UserLog
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isBookmarked']),
      personalNote: jsonSerialization['personalNote'] as String?,
      viewedAt: jsonSerialization['viewedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['viewedAt']),
    );
  }

  static final t = UserLogTable();

  static const db = UserLogRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [UserLog]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static UserLogInclude include() {
    return UserLogInclude._();
  }

  static UserLogIncludeList includeList({
    _is.WhereExpressionBuilder<UserLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserLogTable>? orderBy,
    _is.OrderByListBuilder<UserLogTable>? orderByList,
    UserLogInclude? include,
  }) {
    return UserLogIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserLog.t),
      orderByList: orderByList?.call(UserLog.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class UserLogUpdateTable extends _is.UpdateTable<UserLogTable> {
  UserLogUpdateTable(super.table);

  _is.ColumnValue<String, String> ownerId(String value) => _is.ColumnValue(
    table.ownerId,
    value,
  );

  _is.ColumnValue<int, int> placeReportId(int value) => _is.ColumnValue(
    table.placeReportId,
    value,
  );

  _is.ColumnValue<String, String> placeName(String value) => _is.ColumnValue(
    table.placeName,
    value,
  );

  _is.ColumnValue<String, String> stateOrRegion(String value) =>
      _is.ColumnValue(
        table.stateOrRegion,
        value,
      );

  _is.ColumnValue<String, String> language(String value) => _is.ColumnValue(
    table.language,
    value,
  );

  _is.ColumnValue<String, String> coverPhotoUrl(String? value) =>
      _is.ColumnValue(
        table.coverPhotoUrl,
        value,
      );

  _is.ColumnValue<bool, bool> isBookmarked(bool value) => _is.ColumnValue(
    table.isBookmarked,
    value,
  );

  _is.ColumnValue<String, String> personalNote(String? value) =>
      _is.ColumnValue(
        table.personalNote,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> viewedAt(DateTime value) =>
      _is.ColumnValue(
        table.viewedAt,
        value,
      );
}

class UserLogTable extends _is.Table<int?> {
  UserLogTable({super.tableRelation}) : super(tableName: 'user_log') {
    updateTable = UserLogUpdateTable(this);
    ownerId = _is.ColumnString(
      'ownerId',
      this,
    );
    placeReportId = _is.ColumnInt(
      'placeReportId',
      this,
    );
    placeName = _is.ColumnString(
      'placeName',
      this,
    );
    stateOrRegion = _is.ColumnString(
      'stateOrRegion',
      this,
    );
    language = _is.ColumnString(
      'language',
      this,
    );
    coverPhotoUrl = _is.ColumnString(
      'coverPhotoUrl',
      this,
    );
    isBookmarked = _is.ColumnBool(
      'isBookmarked',
      this,
      hasDefault: true,
    );
    personalNote = _is.ColumnString(
      'personalNote',
      this,
    );
    viewedAt = _is.ColumnDateTime(
      'viewedAt',
      this,
      hasDefault: true,
    );
  }

  late final UserLogUpdateTable updateTable;

  late final _is.ColumnString ownerId;

  late final _is.ColumnInt placeReportId;

  late final _is.ColumnString placeName;

  late final _is.ColumnString stateOrRegion;

  late final _is.ColumnString language;

  late final _is.ColumnString coverPhotoUrl;

  late final _is.ColumnBool isBookmarked;

  late final _is.ColumnString personalNote;

  late final _is.ColumnDateTime viewedAt;

  @override
  List<_is.Column> get columns => [
    id,
    ownerId,
    placeReportId,
    placeName,
    stateOrRegion,
    language,
    coverPhotoUrl,
    isBookmarked,
    personalNote,
    viewedAt,
  ];
}

class UserLogInclude extends _is.IncludeObject {
  UserLogInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => UserLog.t;
}

class UserLogIncludeList extends _is.IncludeList {
  UserLogIncludeList._({
    _is.WhereExpressionBuilder<UserLogTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(UserLog.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => UserLog.t;
}

class UserLogRepository {
  const UserLogRepository._();

  /// Returns a list of [UserLog]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<UserLog>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserLogTable>? orderBy,
    _is.OrderByListBuilder<UserLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<UserLog>(
      where: where?.call(UserLog.t),
      orderBy: orderBy?.call(UserLog.t),
      orderByList: orderByList?.call(UserLog.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [UserLog]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `UserLog.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<UserLog>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserLogTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserLogTable>? orderBy,
    _is.OrderByListBuilder<UserLogTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<UserLog>(
      where: where?.call(UserLog.t),
      orderBy: orderBy?.call(UserLog.t),
      orderByList: orderByList?.call(UserLog.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [UserLog] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<UserLog?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserLogTable>? where,
    int? offset,
    _is.OrderByBuilder<UserLogTable>? orderBy,
    _is.OrderByListBuilder<UserLogTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<UserLog>(
      where: where?.call(UserLog.t),
      orderBy: orderBy?.call(UserLog.t),
      orderByList: orderByList?.call(UserLog.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [UserLog] by its [id] or null if no such row exists.
  Future<UserLog?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<UserLog>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [UserLog]s in the list and returns the inserted rows.
  ///
  /// The returned [UserLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserLog>> insert(
    _is.DatabaseSession session,
    List<UserLog> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<UserLog>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [UserLog] and returns the inserted row.
  ///
  /// The returned [UserLog] will have its `id` field set.
  Future<UserLog> insertRow(
    _is.DatabaseSession session,
    UserLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<UserLog>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [UserLog]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [UserLog]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserLog>> upsert(
    _is.DatabaseSession session,
    List<UserLog> rows, {
    required _is.ColumnSelections<UserLogTable> conflictColumns,
    _is.ColumnSelections<UserLogTable>? updateColumns,
    _is.WhereExpressionBuilder<UserLogTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<UserLog>(
      rows,
      conflictColumns: conflictColumns(UserLog.t),
      updateColumns: updateColumns?.call(UserLog.t),
      updateWhere: updateWhere?.call(UserLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [UserLog] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [UserLog] will have its `id` field set.
  Future<UserLog?> upsertRow(
    _is.DatabaseSession session,
    UserLog row, {
    required _is.ColumnSelections<UserLogTable> conflictColumns,
    _is.ColumnSelections<UserLogTable>? updateColumns,
    _is.WhereExpressionBuilder<UserLogTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<UserLog>(
      row,
      conflictColumns: conflictColumns(UserLog.t),
      updateColumns: updateColumns?.call(UserLog.t),
      updateWhere: updateWhere?.call(UserLog.t),
      transaction: transaction,
    );
  }

  /// Updates all [UserLog]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserLog>> update(
    _is.DatabaseSession session,
    List<UserLog> rows, {
    _is.ColumnSelections<UserLogTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<UserLog>(
      rows,
      columns: columns?.call(UserLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [UserLog]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<UserLog> updateRow(
    _is.DatabaseSession session,
    UserLog row, {
    _is.ColumnSelections<UserLogTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<UserLog>(
      row,
      columns: columns?.call(UserLog.t),
      transaction: transaction,
    );
  }

  /// Updates a single [UserLog] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<UserLog?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<UserLogUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<UserLog>(
      id,
      columnValues: columnValues(UserLog.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [UserLog]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserLog>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<UserLogUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<UserLogTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<UserLogTable>? orderBy,
    _is.OrderByListBuilder<UserLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<UserLog>(
      columnValues: columnValues(UserLog.t.updateTable),
      where: where(UserLog.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(UserLog.t),
      orderByList: orderByList?.call(UserLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [UserLog]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserLog>> delete(
    _is.DatabaseSession session,
    List<UserLog> rows, {
    _is.OrderByBuilder<UserLogTable>? orderBy,
    _is.OrderByListBuilder<UserLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<UserLog>(
      rows,
      orderBy: orderBy?.call(UserLog.t),
      orderByList: orderByList?.call(UserLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [UserLog].
  Future<UserLog> deleteRow(
    _is.DatabaseSession session,
    UserLog row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<UserLog>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<UserLog>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserLogTable> where,
    _is.OrderByBuilder<UserLogTable>? orderBy,
    _is.OrderByListBuilder<UserLogTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<UserLog>(
      where: where(UserLog.t),
      orderBy: orderBy?.call(UserLog.t),
      orderByList: orderByList?.call(UserLog.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<UserLogTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<UserLog>(
      where: where?.call(UserLog.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [UserLog] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<UserLogTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<UserLog>(
      where: where(UserLog.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
