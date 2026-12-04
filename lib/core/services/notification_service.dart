import 'package:connectivity_plus/connectivity_plus.dart';

/// Connectivity and in-app notification state helper.
class NotificationService {
  NotificationService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> hasNetworkConnection() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }
}
