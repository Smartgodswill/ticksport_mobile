import 'dart:io';

enum Environment { dev, staging, production }

abstract final class AppEnv {
  static Environment current = Environment.dev;

  // Set to true when testing on a physical device
  static const bool _isPhysicalDevice = false;

  // Your Mac's LAN IP (en0) — run: ipconfig getifaddr en0
  static const String _hostMachineIp = '192.168.0.198';

  static bool get isDev => current == Environment.dev;
  static bool get isProduction => current == Environment.production;

  static String get _devBaseUrl {
    if (_isPhysicalDevice) {
      return 'http://$_hostMachineIp:3000/api/v1';
    }

    return Platform.isAndroid
        ? 'http://$_hostMachineIp:3000/api/v1'
        : 'http://localhost:3000/api/v1';
  }

  static String get apiBaseUrl => switch (current) {
        Environment.dev => _devBaseUrl,
        Environment.staging => 'https://staging-api.ticksport.com/v1',
        Environment.production => 'https://api.ticksport.com/v1',
      };
}