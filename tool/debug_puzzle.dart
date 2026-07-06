// ignore_for_file: avoid_print
import 'package:numix/core/utils/puzzle_generator.dart';
import 'package:numix/models/difficulty.dart';

void main(List<String> args) {
  final runs = int.tryParse(args.isNotEmpty ? args[0] : '') ?? 100;
  for (var i = 0; i < runs; i++) {
    final puzzle = PuzzleGenerator.generate(Difficulty.easy);
    final testGrid = [for (var row in puzzle) [...row]];
    final solved = PuzzleSolver.solve(testGrid);
    if (!solved) {
      print('failed run=$i');
      print('puzzle:');
      for (var row in puzzle) {
        print(row);
      }
      return;
    }
  }
  print('all $runs puzzles solved successfully.');
}
