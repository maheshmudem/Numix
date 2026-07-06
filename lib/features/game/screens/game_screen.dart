import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:numix/core/theme/app_theme.dart';
import 'package:numix/features/game/providers/sudoku_notifier.dart';
import 'package:numix/features/game/providers/timer_provider.dart';
import 'package:numix/features/game/widgets/game_toolbar.dart';
import 'package:numix/features/game/widgets/number_pad.dart';
import 'package:numix/features/game/widgets/sudoku_grid.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifier = ref.read(sudokuProvider.notifier);
    switch (state) {
      case AppLifecycleState.paused:
        notifier.pauseGame();
        break;
      case AppLifecycleState.resumed:
        notifier.resumeGame();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(sudokuProvider);
    ref.watch(gameTimerProvider); // Keep the timer alive

    return gameState == null
        ? const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        )
        : Scaffold(
          appBar: AppBar(
            title: const Text('Numix'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (gameState.elapsedSeconds >= 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: Text(
                      gameState.formattedTime,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
            ],
          ),
          body: gameState.isCompleted
              ? _buildCompletionScreen(context)
              : Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SudokuGrid(gameState: gameState),
                      if (gameState.mistakesCount > 0)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Mistakes: ${gameState.mistakesCount}',
                            style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.errorColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              GameToolbar(gameState: gameState),
              NumberPad(
                gameState: gameState,
                notesMode: gameState.notesMode,
              ),
            ],
          ),
        );
  }

  Widget _buildCompletionScreen(BuildContext context) {
    final gameState = ref.watch(sudokuProvider)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (gameState.isWon)
            Column(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.successColor,
                  size: 80,
                ),
                const SizedBox(height: 16),
                Text(
                  'Puzzle Solved!',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 24),
                Text(
                  'Time: ${gameState.formattedTime}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (gameState.mistakesCount == 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Perfect! No mistakes!',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.successColor,
                      ),
                    ),
                  ),
              ],
            )
          else
            Column(
              children: [
                const Icon(
                  Icons.error,
                  color: AppColors.errorColor,
                  size: 80,
                ),
                const SizedBox(height: 16),
                Text(
                  'Game Over',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ],
            ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }
}
