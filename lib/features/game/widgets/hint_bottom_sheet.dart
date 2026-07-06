import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// removed unused import: app_theme
import 'package:numix/features/game/providers/sudoku_notifier.dart';
import 'package:numix/models/sudoku_state.dart';

class HintBottomSheet extends ConsumerWidget {
  final SudokuState gameState;

  const HintBottomSheet({super.key, required this.gameState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Need a Hint?',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildHintOption(
            context,
            icon: Icons.lightbulb_outline,
            title: 'Level 1: Guide Me',
            subtitle: 'Highlight a cell that can be solved next.',
            onTap: () {
              final hint = ref.read(sudokuProvider.notifier).getHint();
              if (hint != null) {
                ref.read(sudokuProvider.notifier).selectCell(hint.row, hint.col);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Look at the highlighted cell!')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No easy moves found right now!')),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          _buildHintOption(
            context,
            icon: Icons.auto_awesome,
            title: 'Level 2: Show Number',
            subtitle: 'Reveal the correct digit for a cell.',
            onTap: () {
              final hint = ref.read(sudokuProvider.notifier).getLevel2Hint();
              if (hint != null) {
                ref.read(sudokuProvider.notifier).selectCell(hint.row, hint.col);
                ref.read(sudokuProvider.notifier).placeNumber(hint.row, hint.col, hint.number);
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No single possibilities found right now!')),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          _buildHintOption(
            context,
            icon: Icons.help_outline,
            title: 'Level 3: Explain Why',
            subtitle: 'Get a logical explanation for the selected cell.',
            onTap: () {
              if (gameState.selectedRow < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Select an empty cell first')),
                );
                return;
              }
              final explanation = ref.read(sudokuProvider.notifier).getLevel3Hint(
                gameState.selectedRow,
                gameState.selectedCol,
              );
              if (explanation != null) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logic Explanation'),
                    content: Text(explanation),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Got it'),
                      ),
                    ],
                  ),
                );
                Navigator.pop(context);
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildHintOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
