import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

import '../utils/app_talker.dart';

class DeviceInfoService {
  DeviceInfoService._();

  static const String unknown = 'unknown';
  static const int androidOreo = 26;
  static const int _lowRamThresholdMb = 2048;

  static String _model = unknown;
  static String _manufacturer = unknown;
  static String _osVersion = unknown;
  static bool _isPhysicalDevice = true;
  static int _androidSdkInt = 0;
  static int _totalRamMb = 0;
  static bool _isLowRamDevice = false;
  static bool _initialized = false;
  static String get model => _model;
  static String get manufacturer => _manufacturer;
  static String get osVersion => _osVersion;
  static bool get isPhysicalDevice => _isPhysicalDevice;
  static int get androidSdkInt => _androidSdkInt;
  static int get totalRamMb => _totalRamMb;
  static bool get isLowEndDevice {
    if (_isLowRamDevice) return true;
    if (_totalRamMb > 0 && _totalRamMb < _lowRamThresholdMb) return true;

    return _androidSdkInt > 0 && _androidSdkInt < androidOreo;
  }

  static bool get supportsPictureInPicture =>
      defaultTargetPlatform == TargetPlatform.android &&
      _androidSdkInt >= androidOreo;

  static bool get isInitialized => _initialized;
  static String get fullModel {
    if (_manufacturer == unknown || _model == unknown) return _model;
    if (_model.toLowerCase().startsWith(_manufacturer.toLowerCase())) {
      return _model;
    }
    return '$_manufacturer $_model';
  }

  static Future<void> ensureInitialized() async {
    if (_initialized) return;

    try {
      await _read(DeviceInfoPlugin());
    } catch (error) {
      AppTalker.warning(
        'DeviceInfoService failed to read the device info: $error',
        error,
      );
    }

    _initialized = true;
  }

  static Future<void> _read(DeviceInfoPlugin plugin) async {
    if (kIsWeb) {
      final WebBrowserInfo info = await plugin.webBrowserInfo;
      _model = _orUnknown(info.browserName.name);
      _manufacturer = _orUnknown(info.vendor);
      _osVersion = _orUnknown(info.appVersion);
      _isPhysicalDevice = false;
      return;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final AndroidDeviceInfo info = await plugin.androidInfo;
        _model = _orUnknown(info.model);
        _manufacturer = _orUnknown(info.manufacturer);
        _osVersion = _orUnknown(info.version.release);
        _isPhysicalDevice = info.isPhysicalDevice;
        _androidSdkInt = info.version.sdkInt;
        _totalRamMb = info.physicalRamSize;
        _isLowRamDevice = info.isLowRamDevice;
      case TargetPlatform.iOS:
        final IosDeviceInfo info = await plugin.iosInfo;
        _model = _orUnknown(info.utsname.machine);
        _manufacturer = 'Apple';
        _osVersion = _orUnknown(info.systemVersion);
        _isPhysicalDevice = info.isPhysicalDevice;
      case TargetPlatform.macOS:
        final MacOsDeviceInfo info = await plugin.macOsInfo;
        _model = _orUnknown(info.model);
        _manufacturer = 'Apple';
        _osVersion = _orUnknown(info.osRelease);
      case TargetPlatform.windows:
        final WindowsDeviceInfo info = await plugin.windowsInfo;
        _model = _orUnknown(info.computerName);
        _manufacturer = 'Microsoft';
        _osVersion = _orUnknown(info.productName);
      case TargetPlatform.linux:
        final LinuxDeviceInfo info = await plugin.linuxInfo;
        _model = _orUnknown(info.prettyName);
        _manufacturer = _orUnknown(info.id);
        _osVersion = _orUnknown(info.versionId);
      case TargetPlatform.fuchsia:
        _model = 'fuchsia';
    }
  }

  static String _orUnknown(String? value) {
    final String trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? unknown : trimmed;
  }
}
