import 'package:flutter/material.dart';
// removed unused import: app_theme
import 'package:numix/models/cell_model.dart';

class SudokuCell extends StatelessWidget {
  final Cell cell;
  final bool isSelected;
  final bool isHighlighted;
  final bool isConflict;
  final bool highlightRow;
  final bool highlightCol;
  final bool highlightBox;
  final int? highlightedNumber;
  final VoidCallback onTap;
  final bool largeCellMode;

  const SudokuCell({
    super.key,
    required this.cell,
    required this.isSelected,
    required this.isHighlighted,
    required this.isConflict,
    required this.highlightRow,
    required this.highlightCol,
    required this.highlightBox,
    this.highlightedNumber,
    required this.onTap,
    this.largeCellMode = false,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = Theme.of(context).colorScheme.surface;

    if (isSelected) {
      backgroundColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.3);
    } else if (isConflict) {
      backgroundColor = Theme.of(context).colorScheme.error.withValues(alpha: 0.3);
    } else if (highlightRow || highlightCol || highlightBox) {
      backgroundColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.1);
    } else if (isHighlighted) {
      backgroundColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.2);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
        child: Stack(
          children: [
            // Main number
            if (cell.value != 0)
              Center(
                child: Text(
                  cell.value.toString(),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: cell.isGiven
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else if (cell.notes.isNotEmpty)
              // Pencil marks grid
              _buildNotesGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      crossAxisSpacing: 1,
      mainAxisSpacing: 1,
      children: List.generate(9, (index) {
        final number = index + 1;
        final isNote = cell.notes.contains(number);
        return Center(
          child: Text(
            isNote ? number.toString() : '',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        );
      }),
    );
  }
}
