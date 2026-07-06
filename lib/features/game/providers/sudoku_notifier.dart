import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numix/core/constants/app_constants.dart';
import 'package:numix/core/utils/puzzle_generator.dart';
import 'package:numix/core/utils/puzzle_validator.dart';
import 'package:numix/models/cell_model.dart';
import 'package:numix/models/difficulty.dart';
import 'package:numix/models/sudoku_state.dart';
import 'package:numix/shared/providers/local_storage_provider.dart';

class SudokuNotifier extends StateNotifier<SudokuState?> {
  final SharedPreferences _prefs;
  // Limit history size to prevent excessive memory usage
  static const int _maxHistorySize = 50;

  SudokuNotifier(this._prefs) : super(_loadGameFromStorage(_prefs));

  static SudokuState? _loadGameFromStorage(SharedPreferences prefs) {
    final json = prefs.getString(AppConstants.storageKeyCurrentGame);
    if (json == null) return null;
    try {
      return _deserializeSudokuState(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  /// Create a new game with specified difficulty
  Future<void> createNewGame(Difficulty difficulty) async {
    final puzzleGrid = PuzzleGenerator.generate(difficulty);
    final gridCells = _createGridFromPuzzle(puzzleGrid);

    final newState = SudokuState(
      grid: gridCells,
      history: [gridCells],
      historyIndex: 0,
      notesMode: false,
      difficulty: difficulty,
      startTime: DateTime.now(),
      elapsedSeconds: 0,
      hintsUsed: 0,
      level2HintsUsed: 0,
      level3HintsUsed: 0,
      mistakesCount: 0,
      isPaused: false,
      isCompleted: false,
      isWon: false,
      mistakeModeEnabled: true,
      mistakeFeedbackMode: 'instant',
      selectedRow: -1,
      selectedCol: -1,
    );

    state = newState;
    await _saveGameToStorage(newState);
  }

  /// Place a number in a cell
  Future<void> placeNumber(int row, int col, int number) async {
    if (state == null) return;
    final currentState = state!;

    if (currentState.grid[row][col].isGiven) return;

    // Check validity
    final gridArray = _gridToArray(currentState.grid);
    final isValid = PuzzleSolver.isValid(gridArray, row, col, number);

    if (!isValid && currentState.mistakeModeEnabled) {
      // Handle mistake
      var newState = currentState.copyWith(
        mistakesCount: currentState.mistakesCount + 1,
      );

      if (currentState.mistakeFeedbackMode == 'three_lives' &&
          newState.mistakesCount >= AppConstants.maxMistakes) {
        newState = newState.copyWith(isCompleted: true, isWon: false);
      }

      state = newState;
    } else if (isValid) {
      // Place the number
      final newGrid = _copyGrid(currentState.grid);
      newGrid[row][col] = newGrid[row][col].copyWith(value: number);

      // Auto-remove notes if enabled
      if (currentState.notesMode == false) {
        _autoRemoveNotesIfEnabled(newGrid, row, col, number, currentState);
      }

      var newState = currentState.copyWith(
        grid: newGrid,
        selectedRow: row,
        selectedCol: col,
      );

      // Add to history
      newState = _addToHistory(newState, newGrid);

      // Check if completed
      if (newState.isFilled && PuzzleValidator.isGridValid(_gridToArray(newState.grid))) {
        newState = newState.copyWith(
          isCompleted: true,
          isWon: true,
        );
      }

      state = newState;
      await _saveGameToStorage(newState);
    }
  }

  /// Add a note (pencil mark) to a cell
  Future<void> addNote(int row, int col, int number) async {
    if (state == null) return;
    final currentState = state!;

    if (currentState.grid[row][col].isGiven) return;
    if (currentState.grid[row][col].value != 0) return;

    final newGrid = _copyGrid(currentState.grid);
    final cell = newGrid[row][col];
    final newNotes = Set<int>.from(cell.notes);

    if (newNotes.contains(number)) {
      newNotes.remove(number);
    } else {
      newNotes.add(number);
    }

    newGrid[row][col] = cell.copyWith(notes: newNotes);

    var newState = currentState.copyWith(grid: newGrid);
    newState = _addToHistory(newState, newGrid);

    state = newState;
    await _saveGameToStorage(newState);
  }

  /// Auto-fill all notes for empty cells
  Future<void> autoFillNotes() async {
    if (state == null) return;
    final currentState = state!;

    final newGrid = _copyGrid(currentState.grid);
    final gridArray = _gridToArray(newGrid);

    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (newGrid[row][col].isEmpty && !newGrid[row][col].isGiven) {
          final candidates = PuzzleSolver.getValidCandidates(gridArray, row, col);
          newGrid[row][col] = newGrid[row][col].copyWith(notes: candidates);
        }
      }
    }

    var newState = currentState.copyWith(grid: newGrid);
    newState = _addToHistory(newState, newGrid);

    state = newState;
    await _saveGameToStorage(newState);
  }

  /// Undo last move
  Future<void> undo() async {
    if (state == null) return;
    final currentState = state!;

    if (currentState.historyIndex > 0) {
      final newIndex = currentState.historyIndex - 1;
      final previousGrid = currentState.history[newIndex];

      var newState = currentState.copyWith(
        grid: previousGrid,
        historyIndex: newIndex,
      );

      state = newState;
      await _saveGameToStorage(newState);
    }
  }

  /// Redo last undo
  Future<void> redo() async {
    if (state == null) return;
    final currentState = state!;

    if (currentState.historyIndex < currentState.history.length - 1) {
      final newIndex = currentState.historyIndex + 1;
      final nextGrid = currentState.history[newIndex];

      var newState = currentState.copyWith(
        grid: nextGrid,
        historyIndex: newIndex,
      );

      state = newState;
      await _saveGameToStorage(newState);
    }
  }

  /// Toggle notes mode
  void toggleNotesMode() {
    if (state == null) return;
    state = state!.copyWith(notesMode: !state!.notesMode);
  }

  /// Select a cell
  void selectCell(int row, int col) {
    if (state == null) return;
    state = state!.copyWith(selectedRow: row, selectedCol: col);
  }

  /// Highlight a number
  void highlightNumber(int? number) {
    if (state == null) return;
    state = state!.copyWith(highlightedNumber: number);
  }

  /// Clear cell
  Future<void> clearCell(int row, int col) async {
    if (state == null) return;
    final currentState = state!;

    if (currentState.grid[row][col].isGiven) return;

    final newGrid = _copyGrid(currentState.grid);
    newGrid[row][col] = newGrid[row][col].copyWith(value: 0, notes: {});

    var newState = currentState.copyWith(grid: newGrid);
    newState = _addToHistory(newState, newGrid);

    state = newState;
    await _saveGameToStorage(newState);
  }

  /// Get hint - Level 1: Highlight solvable cell
  ({int row, int col})? getHint() {
    if (state == null) return null;

    final gridArray = _gridToArray(state!.grid);
    final solvableCell = PuzzleSolver.findNextSolvableCell(gridArray);

    if (solvableCell != null) {
      state = state!.copyWith(hintsUsed: state!.hintsUsed + 1);
    }

    return solvableCell;
  }

  /// Get hint - Level 2: Reveal number
  ({int row, int col, int number})? getLevel2Hint() {
    if (state == null) return null;

    final gridArray = _gridToArray(state!.grid);
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (state!.grid[row][col].isEmpty) {
          final candidates = PuzzleSolver.getValidCandidates(gridArray, row, col);
          if (candidates.length == 1) {
            final number = candidates.first;
            state = state!.copyWith(level2HintsUsed: state!.level2HintsUsed + 1);
            return (row: row, col: col, number: number);
          }
        }
      }
    }

    return null;
  }

  /// Get hint - Level 3: Explain why
  String? getLevel3Hint(int row, int col) {
    if (state == null) return null;

    final gridArray = _gridToArray(state!.grid);
    final explanation = PuzzleSolver.getExplanation(gridArray, row, col);

    if (explanation != null) {
      state = state!.copyWith(level3HintsUsed: state!.level3HintsUsed + 1);
    }

    return explanation;
  }

  /// Increment timer
  void incrementTimer() {
    if (state == null || state!.isPaused || state!.isCompleted) return;
    state = state!.copyWith(elapsedSeconds: state!.elapsedSeconds + 1);
  }

  /// Pause game
  void pauseGame() {
    if (state == null) return;
    state = state!.copyWith(isPaused: true);
  }

  /// Resume game
  void resumeGame() {
    if (state == null) return;
    state = state!.copyWith(isPaused: false);
  }

  /// Helper: Create grid from puzzle
  List<List<Cell>> _createGridFromPuzzle(List<List<int>> puzzle) {
    final grid = <List<Cell>>[];
    for (int row = 0; row < 9; row++) {
      final gridRow = <Cell>[];
      for (int col = 0; col < 9; col++) {
        gridRow.add(Cell(
          row: row,
          col: col,
          value: puzzle[row][col],
          givenValue: puzzle[row][col],
        ));
      }
      grid.add(gridRow);
    }
    return grid;
  }

  /// Helper: Convert grid to 2D array for solver
  List<List<int>> _gridToArray(List<List<Cell>> grid) {
    return [for (var row in grid) [for (var cell in row) cell.value]];
  }

  /// Helper: Copy grid
  List<List<Cell>> _copyGrid(List<List<Cell>> grid) {
    return [
      for (var row in grid)
        [for (var cell in row) Cell(
          row: cell.row,
          col: cell.col,
          value: cell.value,
          givenValue: cell.givenValue,
          notes: Set.from(cell.notes),
        )]
    ];
  }

  /// Helper: Auto-remove notes
  void _autoRemoveNotesIfEnabled(
    List<List<Cell>> grid,
    int row,
    int col,
    int number,
    SudokuState currentState,
  ) {
    // Remove from row
    for (int c = 0; c < 9; c++) {
      if (c != col && grid[row][c].notes.contains(number)) {
        final newNotes = Set<int>.from(grid[row][c].notes);
        newNotes.remove(number);
        grid[row][c] = grid[row][c].copyWith(notes: newNotes);
      }
    }

    // Remove from column
    for (int r = 0; r < 9; r++) {
      if (r != row && grid[r][col].notes.contains(number)) {
        final newNotes = Set<int>.from(grid[r][col].notes);
        newNotes.remove(number);
        grid[r][col] = grid[r][col].copyWith(notes: newNotes);
      }
    }

    // Remove from box
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && grid[r][c].notes.contains(number)) {
          final newNotes = Set<int>.from(grid[r][c].notes);
          newNotes.remove(number);
          grid[r][c] = grid[r][c].copyWith(notes: newNotes);
        }
      }
    }
  }

  /// Helper: Add to history with size limit
  SudokuState _addToHistory(SudokuState currentState, List<List<Cell>> newGrid) {
    final newHistory = currentState.history.sublist(0, currentState.historyIndex + 1);
    newHistory.add(_copyGrid(newGrid));

    // Limit history size to prevent memory issues
    if (newHistory.length > _maxHistorySize) {
      newHistory.removeAt(0);
      return currentState.copyWith(
        history: newHistory,
        historyIndex: newHistory.length - 1,
      );
    }

    return currentState.copyWith(
      history: newHistory,
      historyIndex: newHistory.length - 1,
    );
  }

  /// Helper: Save to storage
  Future<void> _saveGameToStorage(SudokuState gameState) async {
    try {
      await _prefs.setString(
        AppConstants.storageKeyCurrentGame,
        jsonEncode(_serializeSudokuState(gameState)),
      );
    } catch (e) {
      // Handle error
    }
  }

  /// Serialization helpers
  static Map<String, dynamic> _serializeSudokuState(SudokuState state) {
    return {
      'grid': _serializeGrid(state.grid),
      'difficulty': state.difficulty.index,
      'startTime': state.startTime.toIso8601String(),
      'elapsedSeconds': state.elapsedSeconds,
      'notesMode': state.notesMode,
      'hintsUsed': state.hintsUsed,
      'level2HintsUsed': state.level2HintsUsed,
      'level3HintsUsed': state.level3HintsUsed,
      'mistakesCount': state.mistakesCount,
      'isPaused': state.isPaused,
      'isCompleted': state.isCompleted,
      'isWon': state.isWon,
      'mistakeFeedbackMode': state.mistakeFeedbackMode,
    };
  }

  static SudokuState _deserializeSudokuState(Map<String, dynamic> json) {
    final grid = _deserializeGrid(json['grid']);
    return SudokuState(
      grid: grid,
      history: [grid],
      historyIndex: 0,
      difficulty: Difficulty.values[json['difficulty']],
      startTime: DateTime.parse(json['startTime']),
      elapsedSeconds: json['elapsedSeconds'],
      notesMode: json['notesMode'],
      hintsUsed: json['hintsUsed'],
      level2HintsUsed: json['level2HintsUsed'] ?? 0,
      level3HintsUsed: json['level3HintsUsed'] ?? 0,
      mistakesCount: json['mistakesCount'],
      isPaused: json['isPaused'],
      isCompleted: json['isCompleted'],
      isWon: json['isWon'],
      mistakeModeEnabled: true,
      mistakeFeedbackMode: json['mistakeFeedbackMode'] ?? 'instant',
      selectedRow: -1,
      selectedCol: -1,
    );
  }

  static List<List> _serializeGrid(List<List<Cell>> grid) {
    return [
      for (var row in grid)
        [
          for (var cell in row)
            {
              'value': cell.value,
              'givenValue': cell.givenValue,
              'notes': cell.notes.toList(),
            }
        ]
    ];
  }

  static List<List<Cell>> _deserializeGrid(List<dynamic> serialized) {
    return [
      for (var row in serialized)
        [
          for (var cellData in row)
            Cell(
              row: (serialized.indexOf(row)),
              col: (row as List).indexOf(cellData),
              value: cellData['value'],
              givenValue: cellData['givenValue'],
              notes: Set<int>.from(cellData['notes']),
            )
        ]
    ];
  }
}

final sudokuProvider =
    StateNotifierProvider<SudokuNotifier, SudokuState?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SudokuNotifier(prefs);
});
