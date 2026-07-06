import 'puzzle_generator.dart';

class PuzzleValidator {
  /// Check if the entire grid is valid and solved
  static bool isGridValid(List<List<int>> grid) {
    // Check all rows
    for (int row = 0; row < 9; row++) {
      final rowValues = <int>{};
      for (int col = 0; col < 9; col++) {
        final value = grid[row][col];
        if (value == 0 || rowValues.contains(value)) return false;
        rowValues.add(value);
      }
      if (rowValues.length != 9) return false;
    }

    // Check all columns
    for (int col = 0; col < 9; col++) {
      final colValues = <int>{};
      for (int row = 0; row < 9; row++) {
        final value = grid[row][col];
        if (value == 0 || colValues.contains(value)) return false;
        colValues.add(value);
      }
      if (colValues.length != 9) return false;
    }

    // Check all 3x3 boxes
    for (int boxRow = 0; boxRow < 9; boxRow += 3) {
      for (int boxCol = 0; boxCol < 9; boxCol += 3) {
        final boxValues = <int>{};
        for (int i = boxRow; i < boxRow + 3; i++) {
          for (int j = boxCol; j < boxCol + 3; j++) {
            final value = grid[i][j];
            if (value == 0 || boxValues.contains(value)) return false;
            boxValues.add(value);
          }
        }
        if (boxValues.length != 9) return false;
      }
    }

    return true;
  }

  /// Check if a specific placement is valid
  static bool isValidPlacement(List<List<int>> grid, int row, int col, int num) {
    return PuzzleSolver.isValid(grid, row, col, num);
  }

  /// Check if grid has any conflicts
  static bool hasConflicts(List<List<int>> grid) {
    // Check rows
    for (int row = 0; row < 9; row++) {
      final values = <int>{};
      for (int col = 0; col < 9; col++) {
        final value = grid[row][col];
        if (value != 0) {
          if (values.contains(value)) return true;
          values.add(value);
        }
      }
    }

    // Check columns
    for (int col = 0; col < 9; col++) {
      final values = <int>{};
      for (int row = 0; row < 9; row++) {
        final value = grid[row][col];
        if (value != 0) {
          if (values.contains(value)) return true;
          values.add(value);
        }
      }
    }

    // Check boxes
    for (int boxRow = 0; boxRow < 9; boxRow += 3) {
      for (int boxCol = 0; boxCol < 9; boxCol += 3) {
        final values = <int>{};
        for (int i = boxRow; i < boxRow + 3; i++) {
          for (int j = boxCol; j < boxCol + 3; j++) {
            final value = grid[i][j];
            if (value != 0) {
              if (values.contains(value)) return true;
              values.add(value);
            }
          }
        }
      }
    }

    return false;
  }
}
