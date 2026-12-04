import '../../../../models/user_model.dart';

/// Contract for persisting and retrieving user contact profiles in SQLite.
abstract class UserRepository {
  Future<UserModel?> getByGoogleUid(String googleUid);
  Future<UserModel?> getById(int id);
  Future<UserModel> saveUserDetails(UserModel user);
}
