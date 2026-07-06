import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// removed unused import: app_theme
import 'package:numix/features/game/providers/sudoku_notifier.dart';
import 'package:numix/features/game/widgets/hint_bottom_sheet.dart';
import 'package:numix/models/sudoku_state.dart';

class GameToolbar extends ConsumerWidget {
  final SudokuState gameState;

  const GameToolbar({
    super.key,
    required this.gameState,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildToolButton(
                context,
                ref,
                icon: Icons.edit,
                label: 'Notes',
                isActive: gameState.notesMode,
                onPressed: () {
                  ref.read(sudokuProvider.notifier).toggleNotesMode();
                },
              ),
              _buildToolButton(
                context,
                ref,
                icon: Icons.undo,
                label: 'Undo',
                onPressed: () {
                  ref.read(sudokuProvider.notifier).undo();
                },
              ),
              _buildToolButton(
                context,
                ref,
                icon: Icons.redo,
                label: 'Redo',
                onPressed: () {
                  ref.read(sudokuProvider.notifier).redo();
                },
              ),
              _buildToolButton(
                context,
                ref,
                icon: Icons.lightbulb_outline,
                label: 'Hint',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => HintBottomSheet(gameState: gameState),
                    backgroundColor: Colors.transparent,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isActive = false,
  }) {
    return Column(
      children: [
        Material(
          color: isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                icon,
                color: isActive ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface,
                size: 24,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
