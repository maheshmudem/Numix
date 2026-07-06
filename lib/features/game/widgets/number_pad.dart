import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// removed unused import: app_theme
import 'package:numix/features/game/providers/sudoku_notifier.dart';
import 'package:numix/models/sudoku_state.dart';

class NumberPad extends ConsumerWidget {
  final SudokuState gameState;
  final bool notesMode;

  const NumberPad({
    super.key,
    required this.gameState,
    this.notesMode = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remaining = gameState.remainingDigits;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 5,
            shrinkWrap: true,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: [
              for (int i = 1; i <= 9; i++)
                _buildNumberButton(
                  context,
                  ref,
                  i,
                  remaining[i] ?? 9,
                ),
              _buildEraseButton(context, ref),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberButton(
    BuildContext context,
    WidgetRef ref,
    int number,
    int remaining,
  ) {
    final isHighlighted = gameState.highlightedNumber == number;
    final isCompleted = remaining == 0;

    return Material(
      color: isHighlighted
          ? Theme.of(context).colorScheme.primary
          : isCompleted
          ? Theme.of(context).dividerColor
          : Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: isCompleted
            ? null
            : () {
          if (gameState.selectedRow < 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Select a cell first')),
            );
            return;
          }

          if (notesMode) {
            ref.read(sudokuProvider.notifier).addNote(
              gameState.selectedRow,
              gameState.selectedCol,
              number,
            );
          } else {
            ref.read(sudokuProvider.notifier).placeNumber(
              gameState.selectedRow,
              gameState.selectedCol,
              number,
            );
          }

          // Highlight this number
          if (!notesMode) {
            ref.read(sudokuProvider.notifier).highlightNumber(number);
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              number.toString(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isCompleted
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (remaining > 0)
              Text(
                'x$remaining',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 10,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEraseButton(BuildContext context, WidgetRef ref) {
    return Material(
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () {
          if (gameState.selectedRow < 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Select a cell first')),
            );
            return;
          }

          ref.read(sudokuProvider.notifier).clearCell(
            gameState.selectedRow,
            gameState.selectedCol,
          );
        },
        child: Center(
          child: Icon(
            Icons.clear,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ),
    );
  }
}
