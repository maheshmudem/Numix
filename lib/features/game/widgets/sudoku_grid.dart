import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:numix/core/constants/app_constants.dart';
import 'package:numix/features/game/providers/sudoku_notifier.dart';
import 'package:numix/features/game/widgets/sudoku_cell.dart';
import 'package:numix/models/cell_model.dart';
import 'package:numix/models/sudoku_state.dart';

class SudokuGrid extends ConsumerWidget {
  final SudokuState gameState;
  final bool showHighlight;

  const SudokuGrid({
    super.key,
    required this.gameState,
    this.showHighlight = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final gridSize = screenWidth - 32; // Account for padding

    // Cache conflict calculations to avoid recomputing on every build
    final conflictCache = _calculateConflicts(gameState.grid);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 9x9 Grid with 3x3 box borders
          Container(
            width: gridSize,
            height: gridSize,
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).dividerColor,
                width: AppConstants.boxBorderWidth,
              ),
            ),
            child: Column(
              children: [
                for (int boxRow = 0; boxRow < 3; boxRow++)
                  Expanded(
                    child: Row(
                      children: [
                        for (int boxCol = 0; boxCol < 3; boxCol++)
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  right: boxCol < 2
                                      ? BorderSide(
                                    color: Theme.of(context).dividerColor,
                                    width: AppConstants.boxBorderWidth,
                                  )
                                      : BorderSide.none,
                                  bottom: boxRow < 2
                                      ? BorderSide(
                                    color: Theme.of(context).dividerColor,
                                    width: AppConstants.boxBorderWidth,
                                  )
                                      : BorderSide.none,
                                ),
                              ),
                              child: Column(
                                children: [
                                  for (int cellRow = 0; cellRow < 3; cellRow++)
                                    Expanded(
                                      child: Row(
                                        children: [
                                          for (int cellCol = 0; cellCol < 3; cellCol++)
                                            Expanded(
                                              child: _buildCell(
                                                context,
                                                ref,
                                                boxRow * 3 + cellRow,
                                                boxCol * 3 + cellCol,
                                                conflictCache,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(BuildContext context, WidgetRef ref, int row, int col, List<List<bool>> conflictCache) {
    final cell = gameState.grid[row][col];
    final isSelected =
        gameState.selectedRow == row && gameState.selectedCol == col;

    // Check if cell is in same row, col, or box as selected
    final isHighlighted = showHighlight &&
        gameState.selectedRow >= 0 &&
        (row == gameState.selectedRow ||
            col == gameState.selectedCol ||
            (row ~/ 3) == (gameState.selectedRow ~/ 3) &&
                (col ~/ 3) == (gameState.selectedCol ~/ 3));

    // Check if number is highlighted
    final numberHighlighted = gameState.highlightedNumber != null &&
        cell.value == gameState.highlightedNumber;

    // Use cached conflict calculation
    final isConflict = conflictCache[row][col];

    return SudokuCell(
      cell: cell,
      isSelected: isSelected || numberHighlighted,
      isHighlighted: isHighlighted,
      isConflict: isConflict,
      highlightRow: gameState.selectedRow == row && showHighlight,
      highlightCol: gameState.selectedCol == col && showHighlight,
      highlightBox:
          (row ~/ 3) == (gameState.selectedRow ~/ 3) &&
          (col ~/ 3) == (gameState.selectedCol ~/ 3) &&
          showHighlight,
      highlightedNumber: gameState.highlightedNumber,
      onTap: () {
        ref.read(sudokuProvider.notifier).selectCell(row, col);
      },
    );
  }

  /// Pre-calculate all conflicts for better performance
  List<List<bool>> _calculateConflicts(List<List<Cell>> grid) {
    final conflicts = List.generate(9, (_) => List<bool>.filled(9, false));

    for (int row = 0; row < 9; row++) {
      for (int col = 0; col < 9; col++) {
        final cell = grid[row][col];
        if (cell.value == 0) continue;

        conflicts[row][col] = _hasConflictOptimized(grid, row, col, cell.value);
      }
    }

    return conflicts;
  }

  bool _hasConflictOptimized(List<List<Cell>> grid, int row, int col, int value) {
    // Check row conflict
    for (int c = 0; c < 9; c++) {
      if (c != col && grid[row][c].value == value) {
        return true;
      }
    }

    // Check column conflict
    for (int r = 0; r < 9; r++) {
      if (r != row && grid[r][col].value == value) {
        return true;
      }
    }

    // Check box conflict
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && grid[r][c].value == value) {
          return true;
        }
      }
    }

    return false;
  }
}
