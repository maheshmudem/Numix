import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numix/core/constants/app_constants.dart';
import 'package:numix/models/settings_model.dart';
import 'package:numix/shared/providers/local_storage_provider.dart';

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SharedPreferences _prefs;

  SettingsNotifier(this._prefs)
      : super(_loadSettingsFromStorage(_prefs));

  static SettingsState _loadSettingsFromStorage(SharedPreferences prefs) {
    final json = prefs.getString(AppConstants.storageKeySettings);
    if (json == null) {
      return SettingsState();
    }
    try {
      return SettingsState.fromJson(jsonDecode(json));
    } catch (e) {
      return SettingsState();
    }
  }

  Future<void> updateTheme(String theme) async {
    state = state.copyWith(theme: theme);
    await _saveToStorage();
  }

  Future<void> updateMistakeFeedback(String mode) async {
    state = state.copyWith(mistakeFeedback: mode);
    await _saveToStorage();
  }

  Future<void> toggleAutoRemoveNotes() async {
    state = state.copyWith(autoRemoveNotes: !state.autoRemoveNotes);
    await _saveToStorage();
  }

  Future<void> toggleHighlightRowColBox() async {
    state = state.copyWith(highlightRowColBox: !state.highlightRowColBox);
    await _saveToStorage();
  }

  Future<void> toggleSoundEffects() async {
    state = state.copyWith(soundEffects: !state.soundEffects);
    await _saveToStorage();
  }

  Future<void> toggleHapticFeedback() async {
    state = state.copyWith(hapticFeedback: !state.hapticFeedback);
    await _saveToStorage();
  }

  Future<void> toggleLeftHandedMode() async {
    state = state.copyWith(leftHandedMode: !state.leftHandedMode);
    await _saveToStorage();
  }

  Future<void> toggleLargeCellMode() async {
    state = state.copyWith(largeCellMode: !state.largeCellMode);
    await _saveToStorage();
  }

  Future<void> toggleShowTimer() async {
    state = state.copyWith(showTimer: !state.showTimer);
    await _saveToStorage();
  }

  Future<void> toggleShowRemainingCount() async {
    state = state.copyWith(showRemainingCount: !state.showRemainingCount);
    await _saveToStorage();
  }

  Future<void> _saveToStorage() async {
    try {
      await _prefs.setString(
        AppConstants.storageKeySettings,
        jsonEncode(state.toJson()),
      );
    } catch (e) {
      // Handle storage error silently for now
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});
