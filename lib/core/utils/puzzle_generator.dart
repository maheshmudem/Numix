import 'dart:math';
import 'package:numix/models/difficulty.dart';

class PuzzleSolver {
  // Cache for validity checks to improve performance
  static final Map<String, bool> _validityCache = {};

  /// Solves the sudoku puzzle using backtracking
  /// Returns true if solvable, false otherwise
  /// If findAll is true, counts all solutions
  static bool solve(List<List<int>> grid, {int maxSolutions = 2}) {
    _validityCache.clear();
    int solutionCount = 0;

    bool backtrack() {
      // Find next empty cell
      for (int row = 0; row < 9; row++) {
        for (int col = 0; col < 9; col++) {
          if (grid[row][col] == 0) {
            // Try each number
            for (int num = 1; num <= 9; num++) {
              if (isValid(grid, row, col, num)) {
                grid[row][col] = num;

                if (backtrack()) {
                  return true;
                }

                grid[row][col] = 0;
              }
            }
            return false;
          }
        }
      }

      // All cells filled - found a solution
      solutionCount++;
      return solutionCount >= maxSolutions;
    }

    backtrack();
    return solutionCount == 1;
  }

  /// Checks if a number is valid at a position with caching
  static bool isValid(List<List<int>> grid, int row, int col, int num) {
    // Create cache key
    final key = '$row,$col,$num,${_gridToString(grid)}';
    if (_validityCache.containsKey(key)) {
      return _validityCache[key]!;
    }

    final result = _isValidUncached(grid, row, col, num);
    _validityCache[key] = result;

    // Limit cache size to prevent memory issues
    if (_validityCache.length > 10000) {
      _validityCache.clear();
    }

    return result;
  }

  /// Uncached validity check
  static bool _isValidUncached(List<List<int>> grid, int row, int col, int num) {
    // Check row
    for (int x = 0; x < 9; x++) {
      if (grid[row][x] == num) return false;
    }

    // Check column
    for (int x = 0; x < 9; x++) {
      if (grid[x][col] == num) return false;
    }

    // Check 3x3 box
    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int i = boxRow; i < boxRow + 3; i++) {
      for (int j = boxCol; j < boxCol + 3; j++) {
        if (grid[i][j] == num) return false;
      }
    }

    return true;
  }

  /// Helper to convert grid to string for caching
  static String _gridToString(List<List<int>> grid) {
    return grid.map((row) => row.join(',')).join(';');
  }

  /// Get all valid candidates for a cell
  static Set<int> getValidCandidates(List<List<int>> grid, int row, int col) {
    if (grid[row][col] != 0) return {};

    final candidates = <int>{};
    for (int num = 1; num <= 9; num++) {
      if (isValid(grid, row, col, num)) {
        candidates.add(num);
      }
    }
    return candidates;
  }

  /// Finds a cell that can be solved logically (for hints)
  static ({int row, int col})? findNextSolvableCell(List<List<int>> grid) {
    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        if (grid[row][col] == 0) {
          final candidates = getValidCandidates(grid, row, col);
          if (candidates.length == 1) {
            return (row: row, col: col);
          }
        }
      }
    }
    return null;
  }

  /// Generates an explanation for why a number must go in a cell
  static String? getExplanation(List<List<int>> grid, int row, int col) {
    if (grid[row][col] != 0) return null;

    final candidates = getValidCandidates(grid, row, col);
    if (candidates.length != 1) {
      return "There are multiple possibilities for this cell. Try looking at other cells first!";
    }

    final val = candidates.first;
    final rowVals = <int>{};
    final colVals = <int>{};
    final boxVals = <int>{};

    for (int i = 0; i < 9; i++) {
      if (grid[row][i] != 0) rowVals.add(grid[row][i]);
      if (grid[i][col] != 0) colVals.add(grid[i][col]);
    }

    int boxRow = (row ~/ 3) * 3;
    int boxCol = (col ~/ 3) * 3;
    for (int i = boxRow; i < boxRow + 3; i++) {
      for (int j = boxCol; j < boxCol + 3; j++) {
        if (grid[i][j] != 0) boxVals.add(grid[i][j]);
      }
    }

    return "Only $val can go here because the row, column, and box already contain most other numbers. Specifically, this cell cannot be ${<int>{...rowVals, ...colVals, ...boxVals}.where((e) => e != val).join(', ')}.";
  }
}

class PuzzleGenerator {
  static final _random = Random();

  /// Generate a valid and unique Sudoku puzzle
  static List<List<int>> generate(Difficulty difficulty, {Random? random}) {
    final rng = random ?? _random;

    for (var attempt = 0; attempt < 10; attempt++) {
      final puzzle = _generatePuzzle(difficulty, rng);
      final testGrid = [for (var row in puzzle) [...row]];
      if (PuzzleSolver.solve(testGrid, maxSolutions: 2)) {
        return puzzle;
      }
    }

    throw StateError('Unable to generate a valid Sudoku puzzle after multiple attempts.');
  }

  static List<List<int>> _generatePuzzle(Difficulty difficulty, Random rng) {
    final completedGrid = _generateCompletedGrid(rng);
    final puzzle = [for (var row in completedGrid) [...row]];
    final cellsToRemove = difficulty.removeCells;

    int removed = 0;
    int attempts = 0;

    while (removed < cellsToRemove && attempts < 2000) {
      final row = rng.nextInt(9);
      final col = rng.nextInt(9);

      if (puzzle[row][col] != 0) {
        final removedValue = puzzle[row][col];
        puzzle[row][col] = 0;

        final testGrid = [for (var r in puzzle) [...r]];
        if (PuzzleSolver.solve(testGrid, maxSolutions: 2)) {
          removed++;
        } else {
          puzzle[row][col] = removedValue;
        }
      }

      attempts++;
    }

    return puzzle;
  }

  /// Generate a completed valid Sudoku grid
  static List<List<int>> _generateCompletedGrid(Random random) {
    final grid = List<List<int>>.generate(
      9,
      (_) => List<int>.generate(9, (_) => 0),
    );

    // Fill diagonal 3x3 boxes (they don't conflict with each other)
    for (int box = 0; box < 3; box++) {
      _fillBox(grid, box * 3, box * 3, random);
    }

    // Fill the rest using backtracking
    _fillRemaining(grid, 0, 3, random);

    return grid;
  }

  /// Fill a 3x3 box with random valid numbers
  static void _fillBox(List<List<int>> grid, int row, int col, Random random) {
    final numbers = List<int>.generate(9, (i) => i + 1);
    numbers.shuffle(random);

    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        grid[row + i][col + j] = numbers[i * 3 + j];
      }
    }
  }

  /// Fill remaining cells using backtracking
  static bool _fillRemaining(List<List<int>> grid, int row, int col, Random random) {
    if (col >= 9) {
      row++;
      col = 0;
    }

    if (row >= 9) {
      return true;
    }

    if (grid[row][col] != 0) {
      return _fillRemaining(grid, row, col + 1, random);
    }

    // Get candidates and shuffle them
    final candidates = <int>[];
    for (int num = 1; num <= 9; num++) {
      if (PuzzleSolver.isValid(grid, row, col, num)) {
        candidates.add(num);
      }
    }
    candidates.shuffle(random);

    for (final num in candidates) {
      grid[row][col] = num;
      if (_fillRemaining(grid, row, col + 1, random)) {
        return true;
      }
      grid[row][col] = 0;
    }

    return false;
  }

  /// Generate a daily challenge puzzle using date as seed
  static List<List<int>> generateDaily(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final seededRandom = Random(seed);
    return generate(Difficulty.medium, random: seededRandom);
  }
}
