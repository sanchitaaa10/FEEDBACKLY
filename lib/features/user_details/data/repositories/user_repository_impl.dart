import 'package:drift/drift.dart';

import '../../../../core/errors/failures.dart';
import '../../../../database/app_database.dart';
import '../../../../models/user_model.dart';
import '../../domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl({required AppDatabase database}) : _db = database;

  final AppDatabase _db;

  UserModel _toDomain(UserRow row) {
    return UserModel(
      id: row.id,
      googleUid: row.googleUid,
      name: row.name,
      email: row.email,
      phone: row.phone,
      organization: row.organization,
      designation: row.designation,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  @override
  Future<UserModel?> getByGoogleUid(String googleUid) async {
    try {
      final row = await _db.userDao.findByGoogleUid(googleUid);
      return row == null ? null : _toDomain(row);
    } catch (e) {
      throw DatabaseFailure('Failed loading user profile: $e');
    }
  }

  @override
  Future<UserModel?> getById(int id) async {
    try {
      final row = await _db.userDao.findById(id);
      return row == null ? null : _toDomain(row);
    } catch (e) {
      throw DatabaseFailure('Failed loading user record: $e');
    }
  }

  @override
  Future<UserModel> saveUserDetails(UserModel user) async {
    try {
      final now = DateTime.now().toUtc();
      final id = await _db.userDao.upsertUser(
        UsersCompanion(
          googleUid: Value(user.googleUid),
          name: Value(user.name.trim()),
          email: Value(user.email.trim()),
          phone: Value(user.phone.trim()),
          organization: Value(
            user.organization?.trim().isEmpty ?? true
                ? null
                : user.organization!.trim(),
          ),
          designation: Value(
            user.designation?.trim().isEmpty ?? true
                ? null
                : user.designation!.trim(),
          ),
          createdAt: Value(user.createdAt),
          updatedAt: Value(now),
        ),
      );
      final saved = await _db.userDao.findById(id);
      if (saved == null) {
        throw const DatabaseFailure('Saved user record could not be read back.');
      }
      return _toDomain(saved);
    } catch (e) {
      if (e is DatabaseFailure) rethrow;
      throw DatabaseFailure('Could not save user details: $e');
    }
  }
}
