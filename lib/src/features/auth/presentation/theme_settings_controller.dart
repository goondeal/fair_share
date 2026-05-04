import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and exposes the user's chosen [ThemeMode].
///
/// Writes to [SharedPreferences] under the key `themeMode`.
/// Defaults to [ThemeMode.system] when no preference has been saved.
class ThemeSettingsController extends StateNotifier<ThemeMode> {
  static const _key = 'themeMode';

  ThemeSettingsController(super.initial);

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  /// Load the persisted value. Returns [ThemeMode.system] as default.
  static Future<ThemeMode> loadInitial() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }
}

/// Provider. Reads the initial value synchronously via [AsyncValue].
/// Use [themeModeProvider] in the widget tree.
final themeSettingsControllerProvider =
    StateNotifierProvider<ThemeSettingsController, ThemeMode>((ref) {
  // Default to system; the app bootstrap overrides this asynchronously.
  return ThemeSettingsController(ThemeMode.system);
});

/// Convenience read for current [ThemeMode].
final themeModeProvider = Provider<ThemeMode>(
  (ref) => ref.watch(themeSettingsControllerProvider),
);
