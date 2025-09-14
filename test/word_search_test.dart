import 'package:flutter_test/flutter_test.dart';
import 'package:verbalis/core/usecases/word_search_generator.dart';

void main() {
  group('WordSearchGenerator', () {
    test('should generate valid level 1', () {
      final puzzle = WordSearchGenerator.generateLevel(1);
      
      expect(puzzle.level, equals(1));
      expect(puzzle.gridSize, greaterThanOrEqualTo(5));
      expect(puzzle.gridSize, lessThanOrEqualTo(7));
      expect(puzzle.words.length, greaterThanOrEqualTo(3));
      expect(puzzle.words.length, lessThanOrEqualTo(5));
      expect(puzzle.grid.length, equals(puzzle.gridSize));
      expect(puzzle.grid[0].length, equals(puzzle.gridSize));
    });

    test('should generate valid level 25', () {
      final puzzle = WordSearchGenerator.generateLevel(25);
      
      expect(puzzle.level, equals(25));
      expect(puzzle.gridSize, greaterThanOrEqualTo(8));
      expect(puzzle.gridSize, lessThanOrEqualTo(10));
      expect(puzzle.words.length, greaterThanOrEqualTo(5));
      expect(puzzle.words.length, lessThanOrEqualTo(8));
    });

    test('should generate valid level 50', () {
      final puzzle = WordSearchGenerator.generateLevel(50);
      
      expect(puzzle.level, equals(50));
      expect(puzzle.gridSize, greaterThanOrEqualTo(11));
      expect(puzzle.gridSize, lessThanOrEqualTo(12));
      expect(puzzle.words.length, greaterThanOrEqualTo(8));
      expect(puzzle.words.length, lessThanOrEqualTo(12));
    });

    test('should have valid word placements', () {
      final puzzle = WordSearchGenerator.generateLevel(1);
      
      for (final word in puzzle.words) {
        expect(word.startRow, greaterThanOrEqualTo(0));
        expect(word.startCol, greaterThanOrEqualTo(0));
        expect(word.endRow, lessThan(puzzle.gridSize));
        expect(word.endCol, lessThan(puzzle.gridSize));
        expect(word.word.isNotEmpty, isTrue);
      }
    });

    test('should have non-empty grid cells', () {
      final puzzle = WordSearchGenerator.generateLevel(1);
      
      for (int i = 0; i < puzzle.gridSize; i++) {
        for (int j = 0; j < puzzle.gridSize; j++) {
          expect(puzzle.grid[i][j].isNotEmpty, isTrue);
        }
      }
    });
  });
}
