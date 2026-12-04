// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_dao.dart';

// ignore_for_file: type=lint
mixin _$FeedbackDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $FeedbackEntriesTable get feedbackEntries => attachedDatabase.feedbackEntries;
  $MediaEntriesTable get mediaEntries => attachedDatabase.mediaEntries;
  FeedbackDaoManager get managers => FeedbackDaoManager(this);
}

class FeedbackDaoManager {
  final _$FeedbackDaoMixin _db;
  FeedbackDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$FeedbackEntriesTableTableManager get feedbackEntries =>
      $$FeedbackEntriesTableTableManager(
        _db.attachedDatabase,
        _db.feedbackEntries,
      );
  $$MediaEntriesTableTableManager get mediaEntries =>
      $$MediaEntriesTableTableManager(_db.attachedDatabase, _db.mediaEntries);
}
