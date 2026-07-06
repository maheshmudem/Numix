import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:numix/features/game/providers/sudoku_notifier.dart';

final gameTimerProvider = Provider.autoDispose<Timer?>((ref) {
  final gameState = ref.watch(sudokuProvider);

  // Don't run timer if no game, game completed, or game paused
  if (gameState == null || gameState.isCompleted || gameState.isPaused) {
    return null;
  }

  final timer = Timer.periodic(const Duration(seconds: 1), (_) {
    // Double-check state before incrementing to avoid unnecessary updates
    final currentState = ref.read(sudokuProvider);
    if (currentState != null && !currentState.isCompleted && !currentState.isPaused) {
      ref.read(sudokuProvider.notifier).incrementTimer();
    }
  });

  ref.onDispose(() {
    timer.cancel();
  });

  return timer;
});
