import 'package:numix/models/cell_model.dart';
import 'package:numix/models/difficulty.dart';

class SudokuState {
  final List<List<Cell>> grid; // 9x9 grid
  final List<List<List<Cell>>> history; // Undo/Redo history
  final int historyIndex; // Current position in history
  final bool notesMode;
  final Difficulty difficulty;
  final DateTime startTime;
  final int elapsedSeconds;
  final int hintsUsed;
  final int level2HintsUsed;
  final int level3HintsUsed;
  final int mistakesCount;
  final bool isPaused;
  final bool isCompleted;
  final bool isWon;
  final bool mistakeModeEnabled; // Instant/End Only/3 Lives
  final String mistakeFeedbackMode; // 'instant', 'end_only', 'three_lives'
  final int selectedRow;
  final int selectedCol;
  final int? highlightedNumber; // Highlighted number from number pad

  SudokuState({
    required this.grid,
    required this.history,
    required this.historyIndex,
    required this.notesMode,
    required this.difficulty,
    required this.startTime,
    required this.elapsedSeconds,
    required this.hintsUsed,
    required this.level2HintsUsed,
    required this.level3HintsUsed,
    required this.mistakesCount,
    required this.isPaused,
    required this.isCompleted,
    required this.isWon,
    required this.mistakeModeEnabled,
    required this.mistakeFeedbackMode,
    required this.selectedRow,
    required this.selectedCol,
    this.highlightedNumber,
  });

  SudokuState copyWith({
    List<List<Cell>>? grid,
    List<List<List<Cell>>>? history,
    int? historyIndex,
    bool? notesMode,
    Difficulty? difficulty,
    DateTime? startTime,
    int? elapsedSeconds,
    int? hintsUsed,
    int? level2HintsUsed,
    int? level3HintsUsed,
    int? mistakesCount,
    bool? isPaused,
    bool? isCompleted,
    bool? isWon,
    bool? mistakeModeEnabled,
    String? mistakeFeedbackMode,
    int? selectedRow,
    int? selectedCol,
    int? highlightedNumber,
  }) {
    return SudokuState(
      grid: grid ?? this.grid,
      history: history ?? this.history,
      historyIndex: historyIndex ?? this.historyIndex,
      notesMode: notesMode ?? this.notesMode,
      difficulty: difficulty ?? this.difficulty,
      startTime: startTime ?? this.startTime,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      level2HintsUsed: level2HintsUsed ?? this.level2HintsUsed,
      level3HintsUsed: level3HintsUsed ?? this.level3HintsUsed,
      mistakesCount: mistakesCount ?? this.mistakesCount,
      isPaused: isPaused ?? this.isPaused,
      isCompleted: isCompleted ?? this.isCompleted,
      isWon: isWon ?? this.isWon,
      mistakeModeEnabled: mistakeModeEnabled ?? this.mistakeModeEnabled,
      mistakeFeedbackMode: mistakeFeedbackMode ?? this.mistakeFeedbackMode,
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
      highlightedNumber: highlightedNumber ?? this.highlightedNumber,
    );
  }

  // Check if puzzle is completely filled (not necessarily solved)
  bool get isFilled {
    for (var row in grid) {
      for (var cell in row) {
        if (cell.isEmpty) return false;
      }
    }
    return true;
  }

  // Get the current time elapsed including paused time
  Duration get totalDuration => Duration(seconds: elapsedSeconds);

  // Format time as MM:SS
  String get formattedTime {
    final minutes = elapsedSeconds ~/ 60;
    final seconds = elapsedSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Get remaining cells to fill
  int get remainingCells {
    int count = 0;
    for (var row in grid) {
      for (var cell in row) {
        if (cell.isEmpty) count++;
      }
    }
    return count;
  }

  // Get count of each digit remaining to place
  Map<int, int> get remainingDigits {
    final counts = <int, int>{};
    for (int i = 1; i <= 9; i++) {
      counts[i] = 9;
    }
    
    for (var row in grid) {
      for (var cell in row) {
        if (cell.value != 0) {
          counts[cell.value] = (counts[cell.value] ?? 9) - 1;
        }
      }
    }
    
    return counts;
  }
}
