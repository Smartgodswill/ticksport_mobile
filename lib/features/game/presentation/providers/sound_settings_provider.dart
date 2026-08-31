import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final soundSettingsProvider = StateNotifierProvider<SoundSettingsNotifier, bool>((ref) {
  return SoundSettingsNotifier();
});

class SoundSettingsNotifier extends StateNotifier<bool> {
  SoundSettingsNotifier() : super(true) {
    _loadPreference();
  }

  void _loadPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = prefs.getBool('game_sound_enabled') ?? true;
    } catch (_) {
      state = true;
    }
  }

  void toggle() async {
    state = !state;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('game_sound_enabled', state);
    } catch (_) {}
  }
}
