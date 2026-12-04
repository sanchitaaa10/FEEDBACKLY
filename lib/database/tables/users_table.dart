import 'package:drift/drift.dart';

/// SQLite `users` table storing owner and submitter contact details.
@DataClassName('UserRow')
@TableIndex(name: 'idx_users_google_uid', columns: {#googleUid}, unique: true)
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get googleUid => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get phone => text()();
  TextColumn get organization => text().nullable()();
  TextColumn get designation => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
