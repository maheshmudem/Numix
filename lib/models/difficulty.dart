enum Difficulty {
  easy,
  medium,
  hard,
  expert,
  master,
}

extension DifficultyExtension on Difficulty {
  String get displayName {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
      case Difficulty.expert:
        return 'Expert';
      case Difficulty.master:
        return 'Master';
    }
  }

  int get givens {
    switch (this) {
      case Difficulty.easy:
        return 42; // 40-45
      case Difficulty.medium:
        return 37; // 35-39
      case Difficulty.hard:
        return 31; // 28-34
      case Difficulty.expert:
        return 25; // 24-27
      case Difficulty.master:
        return 22; // 22-23
    }
  }

  int get removeCells {
    return 81 - givens;
  }
}
