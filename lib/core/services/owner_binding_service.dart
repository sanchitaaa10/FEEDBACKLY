import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

/// Binds the application to the first authorized Google owner account.
class OwnerBindingService {
  OwnerBindingService({FlutterSecureStorage? secureStorage})
      : _storage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  Future<String?> getBoundOwnerUid() =>
      _storage.read(key: AppConstants.boundOwnerUidKey);

  Future<String?> getBoundOwnerEmail() =>
      _storage.read(key: AppConstants.boundOwnerEmailKey);

  /// Verifies [uid] against the bound owner, or binds it if none exists yet.
  Future<bool> verifyOrBindOwner({
    required String uid,
    required String email,
  }) async {
    final existingUid = await getBoundOwnerUid();
    if (existingUid == null || existingUid.isEmpty) {
      await _storage.write(key: AppConstants.boundOwnerUidKey, value: uid);
      await _storage.write(key: AppConstants.boundOwnerEmailKey, value: email);
      return true;
    }
    return existingUid == uid;
  }

  /// Clears owner binding during an explicit owner reset.
  Future<void> resetOwnerBinding() async {
    await _storage.delete(key: AppConstants.boundOwnerUidKey);
    await _storage.delete(key: AppConstants.boundOwnerEmailKey);
  }

  Future<DateTime?> getLastExportDate() async {
    final raw = await _storage.read(key: AppConstants.lastExportTimestampKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<String?> getLastExportPath() =>
      _storage.read(key: AppConstants.lastExportPathKey);

  Future<void> saveLastExportMetadata({
    required DateTime timestamp,
    required String filePath,
  }) async {
    await _storage.write(
      key: AppConstants.lastExportTimestampKey,
      value: timestamp.toIso8601String(),
    );
    await _storage.write(
      key: AppConstants.lastExportPathKey,
      value: filePath,
    );
  }
}
