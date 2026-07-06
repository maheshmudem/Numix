import 'package:numix/models/difficulty.dart';

class StatsState {
  final int gamesStarted;
  final int gamesCompleted;
  final int gamesWon;
  final Map<Difficulty, int> bestTimePerDifficulty; // In seconds
  final Map<Difficulty, int> averageTimePerDifficulty; // In seconds
  final Map<Difficulty, int> gamesPlayedPerDifficulty;
  final int currentStreak;
  final int longestStreak;
  final int noMistakeGames;
  final int totalHintsUsed;
  final int dailyChallengesCompleted;
  final DateTime? lastPlayedDate;

  StatsState({
    this.gamesStarted = 0,
    this.gamesCompleted = 0,
    this.gamesWon = 0,
    Map<Difficulty, int>? bestTimePerDifficulty,
    Map<Difficulty, int>? averageTimePerDifficulty,
    Map<Difficulty, int>? gamesPlayedPerDifficulty,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.noMistakeGames = 0,
    this.totalHintsUsed = 0,
    this.dailyChallengesCompleted = 0,
    this.lastPlayedDate,
  })  : bestTimePerDifficulty = bestTimePerDifficulty ?? {},
        averageTimePerDifficulty = averageTimePerDifficulty ?? {},
        gamesPlayedPerDifficulty = gamesPlayedPerDifficulty ?? {};

  double get winRate {
    if (gamesCompleted == 0) return 0.0;
    return (gamesWon / gamesCompleted) * 100;
  }

  StatsState copyWith({
    int? gamesStarted,
    int? gamesCompleted,
    int? gamesWon,
    Map<Difficulty, int>? bestTimePerDifficulty,
    Map<Difficulty, int>? averageTimePerDifficulty,
    Map<Difficulty, int>? gamesPlayedPerDifficulty,
    int? currentStreak,
    int? longestStreak,
    int? noMistakeGames,
    int? totalHintsUsed,
    int? dailyChallengesCompleted,
    DateTime? lastPlayedDate,
  }) {
    return StatsState(
      gamesStarted: gamesStarted ?? this.gamesStarted,
      gamesCompleted: gamesCompleted ?? this.gamesCompleted,
      gamesWon: gamesWon ?? this.gamesWon,
      bestTimePerDifficulty:
          bestTimePerDifficulty ?? this.bestTimePerDifficulty,
      averageTimePerDifficulty:
          averageTimePerDifficulty ?? this.averageTimePerDifficulty,
      gamesPlayedPerDifficulty:
          gamesPlayedPerDifficulty ?? this.gamesPlayedPerDifficulty,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      noMistakeGames: noMistakeGames ?? this.noMistakeGames,
      totalHintsUsed: totalHintsUsed ?? this.totalHintsUsed,
      dailyChallengesCompleted:
          dailyChallengesCompleted ?? this.dailyChallengesCompleted,
      lastPlayedDate: lastPlayedDate ?? this.lastPlayedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gamesStarted': gamesStarted,
      'gamesCompleted': gamesCompleted,
      'gamesWon': gamesWon,
      'bestTimePerDifficulty': bestTimePerDifficulty.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      'averageTimePerDifficulty': averageTimePerDifficulty.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      'gamesPlayedPerDifficulty': gamesPlayedPerDifficulty.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'noMistakeGames': noMistakeGames,
      'totalHintsUsed': totalHintsUsed,
      'dailyChallengesCompleted': dailyChallengesCompleted,
      'lastPlayedDate': lastPlayedDate?.toIso8601String(),
    };
  }

  factory StatsState.fromJson(Map<String, dynamic> json) {
    return StatsState(
      gamesStarted: json['gamesStarted'] ?? 0,
      gamesCompleted: json['gamesCompleted'] ?? 0,
      gamesWon: json['gamesWon'] ?? 0,
      bestTimePerDifficulty:
          _parseDifficultyMap(json['bestTimePerDifficulty']),
      averageTimePerDifficulty:
          _parseDifficultyMap(json['averageTimePerDifficulty']),
      gamesPlayedPerDifficulty:
          _parseDifficultyMap(json['gamesPlayedPerDifficulty']),
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      noMistakeGames: json['noMistakeGames'] ?? 0,
      totalHintsUsed: json['totalHintsUsed'] ?? 0,
      dailyChallengesCompleted: json['dailyChallengesCompleted'] ?? 0,
      lastPlayedDate: json['lastPlayedDate'] != null
          ? DateTime.parse(json['lastPlayedDate'])
          : null,
    );
  }

  static Map<Difficulty, int> _parseDifficultyMap(
    Map<dynamic, dynamic>? map,
  ) {
    if (map == null) return {};
    final result = <Difficulty, int>{};
    map.forEach((key, value) {
      final difficulty = Difficulty.values
          .firstWhere((e) => e.toString() == key, orElse: () => Difficulty.easy);
      result[difficulty] = value;
    });
    return result;
  }
}
