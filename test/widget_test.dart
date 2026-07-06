import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numix/app.dart';
import 'package:numix/shared/providers/local_storage_provider.dart';
import 'package:numix/core/utils/puzzle_generator.dart';
import 'package:numix/core/utils/puzzle_validator.dart';
import 'package:numix/models/difficulty.dart';

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    // Mock SharedPreferences for testing
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        ],
        child: const NumixApp(),
      ),
    );

    // Verify the app title is present
    expect(find.text('Numix'), findsOneWidget);
  });

  group('Puzzle Generation Tests', () {
    test('Generated puzzle should be valid and solvable', () {
      final puzzle = PuzzleGenerator.generate(Difficulty.easy);

      // Check that puzzle has correct dimensions
      expect(puzzle.length, 9);
      expect(puzzle.every((row) => row.length == 9), true);

      // Check that puzzle has givens (non-zero cells)
      final givenCount = puzzle.expand((row) => row).where((cell) => cell != 0).length;
      expect(givenCount, greaterThan(0));
      expect(givenCount, lessThan(81)); // Should have some empty cells

      // Check that puzzle is solvable
      final testGrid = puzzle.map((row) => [...row]).toList();
      expect(PuzzleSolver.solve(testGrid), true);

      // Check that solution is valid
      expect(PuzzleValidator.isGridValid(testGrid), true);
    });

    test('Different difficulties should have appropriate givens', () {
      final easyPuzzle = PuzzleGenerator.generate(Difficulty.easy);
      final mediumPuzzle = PuzzleGenerator.generate(Difficulty.medium);
      final hardPuzzle = PuzzleGenerator.generate(Difficulty.hard);

      final easyGivens = easyPuzzle.expand((row) => row).where((cell) => cell != 0).length;
      final mediumGivens = mediumPuzzle.expand((row) => row).where((cell) => cell != 0).length;
      final hardGivens = hardPuzzle.expand((row) => row).where((cell) => cell != 0).length;

      // Easy should have more givens than hard
      expect(easyGivens, greaterThan(hardGivens));
      expect(mediumGivens, greaterThan(hardGivens));
      expect(easyGivens, greaterThanOrEqualTo(mediumGivens));
    });

    test('Daily challenge should be consistent for same date', () {
      final date = DateTime(2024, 1, 1);
      final puzzle1 = PuzzleGenerator.generateDaily(date);
      final puzzle2 = PuzzleGenerator.generateDaily(date);

      // Same date should generate same puzzle
      expect(puzzle1, equals(puzzle2));
    });

    test('Puzzle solver should correctly validate moves', () {
      final grid = List.generate(9, (_) => List<int>.filled(9, 0));

      // Empty grid should allow any valid move
      expect(PuzzleSolver.isValid(grid, 0, 0, 5), true);

      // Place a number and check conflicts
      grid[0][0] = 5;
      expect(PuzzleSolver.isValid(grid, 0, 1, 5), false); // Same row
      expect(PuzzleSolver.isValid(grid, 1, 0, 5), false); // Same column
      expect(PuzzleSolver.isValid(grid, 0, 1, 3), true);  // Different number, valid
    });
  });

  group('Puzzle Validator Tests', () {
    test('Valid complete grid should pass validation', () {
      final validGrid = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
      ];

      expect(PuzzleValidator.isGridValid(validGrid), true);
    });

    test('Invalid grid with duplicates should fail validation', () {
      final invalidGrid = [
        [5, 3, 4, 6, 7, 8, 9, 1, 2],
        [5, 7, 2, 1, 9, 5, 3, 4, 8], // Duplicate 5 in first column
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
      ];

      expect(PuzzleValidator.isGridValid(invalidGrid), false);
    });
  });
}
