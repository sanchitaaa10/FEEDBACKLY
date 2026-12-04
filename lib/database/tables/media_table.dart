import 'package:drift/drift.dart';

import 'feedback_table.dart';

/// SQLite `media` table storing paths & metadata for attached screenshots/videos.
@DataClassName('MediaRow')
@TableIndex(name: 'idx_media_feedback_id', columns: {#feedbackId})
class MediaEntries extends Table {
  @override
  String get tableName => 'media';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get feedbackId => integer().references(
        FeedbackEntries,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get fileName => text()();
  TextColumn get filePath => text()();
  TextColumn get mediaType => text()();
  IntColumn get fileSize => integer()();
  DateTimeColumn get createdAt => dateTime()();
}
