import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_constants.dart';
import 'daos/feedback_dao.dart';
import 'daos/media_dao.dart';
import 'daos/user_dao.dart';
import 'tables/feedback_table.dart';
import 'tables/media_table.dart';
import 'tables/users_table.dart';

part 'app_database.g.dart';

/// Primary relational SQLite database powered by Drift.
@DriftDatabase(
  tables: [Users, FeedbackEntries, MediaEntries],
  daos: [UserDao, FeedbackDao, MediaDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for unit and integration tests using an in-memory executor.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Future schema migrations will be handled incrementally here.
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON;');
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final appDir = await getApplicationDocumentsDirectory();
    final file = File(p.join(appDir.path, AppConstants.databaseFileName));
    return NativeDatabase.createInBackground(file);
  });
}
