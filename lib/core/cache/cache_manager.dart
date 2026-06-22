import 'dart:convert';
import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cache_keys.dart';

class CacheManager {
  // ─── Singleton ─────────────────────────────────────────────────────────────
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;
  CacheManager._internal();

  final FlutterSecureStorage _secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    dev.log('CacheManager initialized', name: 'CacheManager');
  }

  Future<void> _ensurePrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // AUTH  (FlutterSecureStorage)
  // ══════════════════════════════════════════════════════════════════════════

  // ─── JWT (single long-lived token from backend) ───────────────────────────

  Future<void> saveJwt(String token) =>
      _secure.write(key: CacheKeys.jwt, value: token);

  Future<String?> getJwt() => _secure.read(key: CacheKeys.jwt);

  Future<void> deleteJwt() => _secure.delete(key: CacheKeys.jwt);

  Future<void> saveAccessToken(String token) async {
    await _secure.write(key: CacheKeys.accessToken, value: token);
    dev.log('Access token saved', name: 'CacheManager');
  }

  Future<String?> getAccessToken() =>
      _secure.read(key: CacheKeys.accessToken);

  Future<void> saveRefreshToken(String token) async {
    await _secure.write(key: CacheKeys.refreshToken, value: token);
    dev.log('Refresh token saved', name: 'CacheManager');
  }

  Future<String?> getRefreshToken() =>
      _secure.read(key: CacheKeys.refreshToken);

  Future<void> saveTokenExpiry(DateTime expiry) async {
    await _secure.write(
      key: CacheKeys.tokenExpiryTime,
      value: expiry.toIso8601String(),
    );
  }

  Future<DateTime?> getTokenExpiry() async {
    final val = await _secure.read(key: CacheKeys.tokenExpiryTime);
    return val != null ? DateTime.tryParse(val) : null;
  }

  Future<bool> isTokenExpired() async {
    final expiry = await getTokenExpiry();
    if (expiry == null) return true;
    return DateTime.now().isAfter(expiry);
  }

  // ─── User ─────────────────────────────────────────────────────────────────

  Future<void> saveUser(Map<String, dynamic> user) async {
    await _secure.write(key: CacheKeys.userData, value: jsonEncode(user));
    dev.log('User data saved', name: 'CacheManager');
  }

  Future<Map<String, dynamic>?> getUser() async {
    final data = await _secure.read(key: CacheKeys.userData);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> saveUserId(String id) async {
    await _secure.write(key: CacheKeys.userId, value: id);
  }

  Future<String?> getUserId() => _secure.read(key: CacheKeys.userId);

  Future<void> saveEmail(String email) async {
    await _secure.write(key: CacheKeys.email, value: email);
    dev.log('Email saved', name: 'CacheManager');
  }

  Future<String?> getEmail() => _secure.read(key: CacheKeys.email);

  Future<void> saveFcmToken(String token) async {
    await _secure.write(key: CacheKeys.fcmToken, value: token);
  }

  Future<String?> getFcmToken() => _secure.read(key: CacheKeys.fcmToken);

  // ══════════════════════════════════════════════════════════════════════════
  // APP SETTINGS  (SharedPreferences)
  // ══════════════════════════════════════════════════════════════════════════

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _ensurePrefs();
    final isDark = mode == ThemeMode.dark;
    final isSystem = mode == ThemeMode.system;
    await _prefs!.setBool(CacheKeys.isDarkMode, isDark);
    await _prefs!.setBool(CacheKeys.useSystemTheme, isSystem);
    dev.log('Theme saved: $mode', name: 'CacheManager');
  }

  ThemeMode getThemeMode() {
    final isSystem = _prefs?.getBool(CacheKeys.useSystemTheme) ?? false;
    if (isSystem) return ThemeMode.system;
    final isDark = _prefs?.getBool(CacheKeys.isDarkMode) ?? true;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> saveBiometrics({required bool enabled}) async {
    await _ensurePrefs();
    await _prefs!.setBool(CacheKeys.biometricsEnabled, enabled);
    dev.log('Biometrics: $enabled', name: 'CacheManager');
  }

  bool getBiometrics() =>
      _prefs?.getBool(CacheKeys.biometricsEnabled) ?? false;

  Future<void> saveNotifications({required bool enabled}) async {
    await _ensurePrefs();
    await _prefs!.setBool(CacheKeys.notificationsEnabled, enabled);
    dev.log('Notifications: $enabled', name: 'CacheManager');
  }

  bool getNotifications() =>
      _prefs?.getBool(CacheKeys.notificationsEnabled) ?? true;

  Future<void> setOnboardingCompleted() async {
    await _ensurePrefs();
    await _prefs!.setBool(CacheKeys.onboardingCompleted, true);
    dev.log('Onboarding completed', name: 'CacheManager');
  }

  bool isOnboardingCompleted() =>
      _prefs?.getBool(CacheKeys.onboardingCompleted) ?? false;

  Future<void> saveSelectedSport(String sport) async {
    await _ensurePrefs();
    await _prefs!.setString(CacheKeys.selectedSport, sport);
  }

  String getSelectedSport() =>
      _prefs?.getString(CacheKeys.selectedSport) ?? 'ALL';

  Future<void> saveOddsFormat(String format) async {
    await _ensurePrefs();
    await _prefs!.setString(CacheKeys.oddsFormat, format);
  }

  String getOddsFormat() =>
      _prefs?.getString(CacheKeys.oddsFormat) ?? 'american';

  // ══════════════════════════════════════════════════════════════════════════
  // CLEAR
  // ══════════════════════════════════════════════════════════════════════════

  /// Wipe tokens + user on logout. Keeps app settings.
  Future<void> clearAuth() async {
    await _secure.delete(key: CacheKeys.jwt);
    await _secure.delete(key: CacheKeys.accessToken);
    await _secure.delete(key: CacheKeys.refreshToken);
    await _secure.delete(key: CacheKeys.tokenExpiryTime);
    await _secure.delete(key: CacheKeys.userData);
    await _secure.delete(key: CacheKeys.userId);
    await _secure.delete(key: CacheKeys.email);
    dev.log('Auth cache cleared', name: 'CacheManager');
  }

  /// Nuclear — wipes everything including settings.
  Future<void> clearAll() async {
    await _secure.deleteAll();
    await _prefs?.clear();
    dev.log('All cache cleared', name: 'CacheManager');
  }
}

/// Riverpod provider — returns the singleton.
/// Call CacheManager().init() in main() before this is accessed.
final cacheManagerProvider = Provider<CacheManager>(
  (_) => CacheManager(),
);
