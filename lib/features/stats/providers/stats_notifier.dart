import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numix/core/constants/app_constants.dart';
import 'package:numix/models/stats_model.dart';
import 'package:numix/models/difficulty.dart';
import 'package:numix/shared/providers/local_storage_provider.dart';

class StatsNotifier extends StateNotifier<StatsState> {
  final SharedPreferences _prefs;

  StatsNotifier(this._prefs) : super(_loadStatsFromStorage(_prefs));

  static StatsState _loadStatsFromStorage(SharedPreferences prefs) {
    final json = prefs.getString(AppConstants.storageKeyStats);
    if (json == null) {
      return StatsState();
    }
    try {
      return StatsState.fromJson(jsonDecode(json));
    } catch (e) {
      return StatsState();
    }
  }

  Future<void> recordGameStarted() async {
    state = state.copyWith(gamesStarted: state.gamesStarted + 1);
    await _saveToStorage();
  }

  Future<void> recordGameCompleted(
    Difficulty difficulty,
    int elapsedSeconds,
    bool withoutMistakes,
  ) async {
    final bestTimes = Map<Difficulty, int>.from(state.bestTimePerDifficulty);
    if (!bestTimes.containsKey(difficulty) ||
        bestTimes[difficulty]! > elapsedSeconds) {
      bestTimes[difficulty] = elapsedSeconds;
    }

    // Update average time
    final averageTimes = Map<Difficulty, int>.from(state.averageTimePerDifficulty);
    final gamesPlayed =
        Map<Difficulty, int>.from(state.gamesPlayedPerDifficulty);
    final currentCount = gamesPlayed[difficulty] ?? 0;
    final currentAvg = averageTimes[difficulty] ?? 0;

    averageTimes[difficulty] =
        ((currentAvg * currentCount) + elapsedSeconds) ~/ (currentCount + 1);
    gamesPlayed[difficulty] = currentCount + 1;

    int newStreak = state.currentStreak + 1;
    int newLongestStreak =
        newStreak > state.longestStreak ? newStreak : state.longestStreak;

    state = state.copyWith(
      gamesCompleted: state.gamesCompleted + 1,
      gamesWon: state.gamesWon + 1,
      bestTimePerDifficulty: bestTimes,
      averageTimePerDifficulty: averageTimes,
      gamesPlayedPerDifficulty: gamesPlayed,
      currentStreak: newStreak,
      longestStreak: newLongestStreak,
      noMistakeGames: withoutMistakes ? state.noMistakeGames + 1 : state.noMistakeGames,
      lastPlayedDate: DateTime.now(),
    );

    await _saveToStorage();
  }

  Future<void> recordGameAbandoned() async {
    state = state.copyWith(gamesCompleted: state.gamesCompleted + 1);
    await _saveToStorage();
  }

  Future<void> addHintUsed() async {
    state = state.copyWith(totalHintsUsed: state.totalHintsUsed + 1);
    await _saveToStorage();
  }

  Future<void> recordDailyChallengeCompleted() async {
    state = state.copyWith(
      dailyChallengesCompleted: state.dailyChallengesCompleted + 1,
    );
    await _saveToStorage();
  }

  Future<void> _saveToStorage() async {
    try {
      await _prefs.setString(
        AppConstants.storageKeyStats,
        jsonEncode(state.toJson()),
      );
    } catch (e) {
      // Handle error silently
    }
  }
}

final statsProvider =
    StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StatsNotifier(prefs);
});
