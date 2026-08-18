import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';

enum VersionStatus { loading, valid, updateRequired }

class VersionCheckState {
  final VersionStatus status;
  final String? errorMessage;
  final String? downloadUrl;

  const VersionCheckState({
    required this.status,
    this.errorMessage,
    this.downloadUrl,
  });

  const VersionCheckState.loading()
      : status = VersionStatus.loading,
        errorMessage = null,
        downloadUrl = null;

  const VersionCheckState.valid()
      : status = VersionStatus.valid,
        errorMessage = null,
        downloadUrl = null;
}

class VersionCheckNotifier extends Notifier<VersionCheckState> {
  @override
  VersionCheckState build() {
    // Default to valid immediately so the app never blocks on network version check
    return const VersionCheckState.valid();
  }

  Future<void> checkVersion() async {
    try {
      final dio = ref.read(dioClientProvider);
      final response = await dio.get(ApiConstants.configVersion);
      
      final Map<String, dynamic> data = response.data as Map<String, dynamic>;
      final platformKey = Platform.isAndroid ? 'android' : 'ios';
      final platformData = data[platformKey] as Map<String, dynamic>?;

      if (platformData != null) {
        final versionData = platformData['version'] as Map<String, dynamic>?;
        final String minVersion = versionData?['minimum'] as String? ?? '1.0.0';
        final String downloadUrl = platformData['download_url'] as String? ?? '';
        final statusData = platformData['status'] as Map<String, dynamic>?;
        final message = statusData?['message']?['en'] as String? ?? 'Please update to the latest version to continue.';

        final currentVersion = AppConstants.appVersion;

        if (_compareVersions(currentVersion, minVersion) < 0) {
          state = VersionCheckState(
            status: VersionStatus.updateRequired,
            downloadUrl: downloadUrl,
            errorMessage: message,
          );
          return;
        }
      }
      
      state = const VersionCheckState.valid();
    } catch (e) {
      debugPrint('[VersionCheckNotifier] Error checking version: $e');
      // On network failure, we default to valid so the user isn't blocked offline,
      // or we could show an error. Defaulting to valid is standard UX for version checks.
      state = const VersionCheckState.valid();
    }
  }

  int _compareVersions(String v1, String v2) {
    final List<int> parts1 = v1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final List<int> parts2 = v2.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    for (int i = 0; i < 3; i++) {
      final int val1 = i < parts1.length ? parts1[i] : 0;
      final int val2 = i < parts2.length ? parts2[i] : 0;
      if (val1 < val2) return -1;
      if (val1 > val2) return 1;
    }
    return 0;
  }
}

final versionCheckProvider = NotifierProvider<VersionCheckNotifier, VersionCheckState>(
  VersionCheckNotifier.new,
);
