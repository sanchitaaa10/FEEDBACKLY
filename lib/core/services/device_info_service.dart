import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../models/feedback_model.dart';
import '../utils/app_logger.dart';

/// Automatically captures device model, OS, OS version, and app version.
abstract class DeviceInfoService {
  Future<DeviceInfoModel> getDeviceInfo();
}

class PlatformDeviceInfoService implements DeviceInfoService {
  PlatformDeviceInfoService({
    DeviceInfoPlugin? deviceInfoPlugin,
  }) : _deviceInfoPlugin = deviceInfoPlugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _deviceInfoPlugin;

  @override
  Future<DeviceInfoModel> getDeviceInfo() async {
    var appVersion = '1.0.0+1';
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    } catch (e) {
      AppLogger.error('DeviceInfoService', 'Failed reading PackageInfo', e);
    }

    try {
      if (!kIsWeb && Platform.isAndroid) {
        final android = await _deviceInfoPlugin.androidInfo;
        final model = '${android.manufacturer} ${android.model}'.trim();
        return DeviceInfoModel(
          deviceModel: model.isEmpty ? 'Android Device' : model,
          operatingSystem: 'Android',
          osVersion: 'Android ${android.version.release} (SDK ${android.version.sdkInt})',
          appVersion: appVersion,
        );
      }

      if (!kIsWeb && Platform.isIOS) {
        final ios = await _deviceInfoPlugin.iosInfo;
        final model = ios.utsname.machine.isNotEmpty
            ? '${ios.name} (${ios.utsname.machine})'
            : ios.model;
        return DeviceInfoModel(
          deviceModel: model,
          operatingSystem: ios.systemName,
          osVersion: ios.systemVersion,
          appVersion: appVersion,
        );
      }

      if (!kIsWeb && Platform.isMacOS) {
        final mac = await _deviceInfoPlugin.macOsInfo;
        return DeviceInfoModel(
          deviceModel: mac.model,
          operatingSystem: 'macOS',
          osVersion: mac.osRelease,
          appVersion: appVersion,
        );
      }
    } catch (e) {
      AppLogger.error('DeviceInfoService', 'Failed reading device info', e);
    }

    return DeviceInfoModel(
      deviceModel: kIsWeb ? 'Web Browser' : Platform.operatingSystem,
      operatingSystem: kIsWeb ? 'Web' : Platform.operatingSystem,
      osVersion: kIsWeb ? 'N/A' : Platform.operatingSystemVersion,
      appVersion: appVersion,
    );
  }
}
