import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/users_table.dart';

part 'user_dao.g.dart';

/// Data Access Object for `users` table CRUD operations.
@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  Future<UserRow?> findByGoogleUid(String googleUid) {
    return (select(users)..where((u) => u.googleUid.equals(googleUid)))
        .getSingleOrNull();
  }

  Future<UserRow?> findById(int id) {
    return (select(users)..where((u) => u.id.equals(id))).getSingleOrNull();
  }

  Future<int> upsertUser(UsersCompanion entry) async {
    final existing = await findByGoogleUid(entry.googleUid.value);
    if (existing == null) {
      return into(users).insert(entry);
    }
    await (update(users)..where((u) => u.id.equals(existing.id))).write(
      UsersCompanion(
        name: entry.name,
        email: entry.email,
        phone: entry.phone,
        organization: entry.organization,
        designation: entry.designation,
        updatedAt: entry.updatedAt,
      ),
    );
    return existing.id;
  }

  Future<int> deleteAllUsers() => delete(users).go();
}
