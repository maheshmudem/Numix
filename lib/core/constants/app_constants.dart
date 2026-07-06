class AppConstants {
  // Grid Constants
  static const int gridSize = 9;
  static const int boxSize = 3;
  static const int maxNumber = 9;

  // UI Constants
  static const double gridSpacing = 2.0;
  static const double boxBorderWidth = 2.0;
  static const double cellBorderWidth = 0.5;

  // Game Constants
  static const int maxHints = 3;
  static const int maxLevel2Hints = 3;
  static const int maxLevel3Hints = 1;
  static const int maxMistakes = 3;

  // Timer
  static const int timerUpdateInterval = 1; // seconds

  // Storage Keys
  static const String storageKeyCurrentGame = 'currentGame';
  static const String storageKeyGameHistory = 'gameHistory';
  static const String storageKeySettings = 'settings';
  static const String storageKeyStats = 'stats';
  static const String storageKeyLastPlayedDate = 'lastPlayedDate';
  static const String storageKeyDailyChallengeSeed = 'dailyChallengeSeed';

  // Animation Durations
  static const Duration cellPlacementDuration = Duration(milliseconds: 150);
  static const Duration highlightDuration = Duration(milliseconds: 200);
  static const Duration errorFlashDuration = Duration(milliseconds: 400);
  static const Duration successAnimationDuration = Duration(milliseconds: 600);
}
