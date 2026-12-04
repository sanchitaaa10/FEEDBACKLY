import 'package:drift/drift.dart';

import 'users_table.dart';

/// SQLite `feedback` table storing structured bug reports and feedback entries.
@DataClassName('FeedbackRow')
@TableIndex(name: 'idx_feedback_uid', columns: {#feedbackUid}, unique: true)
@TableIndex(name: 'idx_feedback_user_id', columns: {#userId})
@TableIndex(name: 'idx_feedback_category', columns: {#category})
@TableIndex(name: 'idx_feedback_severity', columns: {#severity})
@TableIndex(name: 'idx_feedback_created_at', columns: {#createdAt})
class FeedbackEntries extends Table {
  @override
  String get tableName => 'feedback';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get feedbackUid => text()();
  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get category => text()();
  TextColumn get description => text()();
  TextColumn get severity => text()();
  TextColumn get reproducibility => text()();
  TextColumn get expectedResult => text().withDefault(const Constant(''))();
  TextColumn get actualResult => text().withDefault(const Constant(''))();
  TextColumn get reproductionSteps => text().withDefault(const Constant(''))();
  TextColumn get deviceModel => text()();
  TextColumn get operatingSystem => text()();
  TextColumn get osVersion => text()();
  TextColumn get appVersion => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
