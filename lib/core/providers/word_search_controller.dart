import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:verbalis/core/models/word_search.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/core/usecases/word_search_generator.dart';

final wordSearchControllerProvider = StateNotifierProvider<WordSearchController, AsyncValue<WordSearchState>>((ref) {
  return WordSearchController(ref);
});

class WordSearchController extends StateNotifier<AsyncValue<WordSearchState>> {
  final Ref _ref;
  
  WordSearchController(this._ref) : super(const AsyncValue.loading()) {
    _loadCurrentLevel();
  }

  Future<void> _loadCurrentLevel() async {
    try {
      final settings = _ref.read(settingsProvider);
      final currentLevel = settings.currentLevel;
      await loadLevel(currentLevel);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> loadLevel(int level) async {
    state = const AsyncValue.loading();
    
    try {
      final puzzle = WordSearchGenerator.generateLevel(level);
      final initialState = WordSearchState(puzzle: puzzle);
      
      state = AsyncValue.data(initialState);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void selectCell(int row, int col) {
    state.whenData((currentState) {
      if (currentState.isCompleted) return;
      
      final newSelections = List<WordSearchSelection>.from(currentState.selections);
      
      if (newSelections.isEmpty) {
        // Start new selection
        newSelections.add(WordSearchSelection(
          startRow: row,
          startCol: col,
          endRow: row,
          endCol: col,
        ));
      } else {
        final lastSelection = newSelections.last;
        
        // Check if this is a valid continuation of the selection
        if (_isValidSelection(lastSelection, row, col)) {
          // Update the end position
          newSelections[newSelections.length - 1] = WordSearchSelection(
            startRow: lastSelection.startRow,
            startCol: lastSelection.startCol,
            endRow: row,
            endCol: col,
          );
        } else {
          // Start new selection
          newSelections.add(WordSearchSelection(
            startRow: row,
            startCol: col,
            endRow: row,
            endCol: col,
          ));
        }
      }
      
      state = AsyncValue.data(currentState.copyWith(selections: newSelections));
    });
  }

  void clearSelection() {
    state.whenData((currentState) {
      state = AsyncValue.data(currentState.copyWith(selections: []));
    });
  }

  void submitSelection() {
    state.whenData((currentState) {
      if (currentState.selections.isEmpty) return;
      
      final selection = currentState.selections.last;
      final selectedWord = _getSelectedWord(currentState.puzzle, selection);
      
      if (selectedWord.isEmpty) {
        clearSelection();
        return;
      }
      
      // Check if this word matches any of the puzzle words
      final wordIndex = _findWordIndex(currentState.puzzle.words, selectedWord, selection);
      
      if (wordIndex != -1 && !currentState.foundWordIndexes.contains(wordIndex)) {
        // Word found!
        final newFoundWords = List<int>.from(currentState.foundWordIndexes)..add(wordIndex);
        final isCompleted = newFoundWords.length == currentState.puzzle.words.length;
        
        state = AsyncValue.data(currentState.copyWith(
          foundWordIndexes: newFoundWords,
          selections: [],
          isCompleted: isCompleted,
        ));
        
        if (isCompleted) {
          _finishLevel();
        }
      } else {
        // Wrong word
        clearSelection();
      }
    });
  }

  void useHint() {
    state.whenData((currentState) {
      if (currentState.isCompleted) return;
      
      // Find a word that hasn't been found yet
      final unfoundWords = <int>[];
      for (int i = 0; i < currentState.puzzle.words.length; i++) {
        if (!currentState.foundWordIndexes.contains(i)) {
          unfoundWords.add(i);
        }
      }
      
      if (unfoundWords.isNotEmpty) {
        final randomIndex = unfoundWords[DateTime.now().millisecondsSinceEpoch % unfoundWords.length];
        final word = currentState.puzzle.words[randomIndex];
        
        // Highlight the word temporarily
        final hintSelection = WordSearchSelection(
          startRow: word.startRow,
          startCol: word.startCol,
          endRow: word.endRow,
          endCol: word.endCol,
        );
        
        state = AsyncValue.data(currentState.copyWith(
          selections: [hintSelection],
          hintsUsed: currentState.hintsUsed + 1,
        ));
        
        // Clear hint after 2 seconds
        Future.delayed(const Duration(seconds: 2), () {
          clearSelection();
        });
      }
    });
  }

  void nextLevel() async {
    state.whenData((currentState) async {
      final nextLevel = currentState.puzzle.level + 1;
      await loadLevel(nextLevel);
      // Level is already updated in settings by _finishLevel
    });
  }

  void hideLevelCompletion() {
    state.whenData((currentState) {
      state = AsyncValue.data(currentState.copyWith(showLevelCompletion: false));
    });
  }

  Future<void> _finishLevel() async {
    // Update current level in settings
    state.whenData((currentState) async {
      final nextLevel = currentState.puzzle.level + 1;
      _ref.read(settingsProvider.notifier).setCurrentLevel(nextLevel);
      
      // Mark level as completed (for visual feedback)
      state = AsyncValue.data(currentState.copyWith(isCompleted: true));
      
      // Show level completion screen after delay
      _showLevelCompletionAfterDelay();
    });
  }

  void _showLevelCompletionAfterDelay() {
    // Wait 5 seconds before showing completion screen
    Future.delayed(const Duration(seconds: 5), () {
      // Check if the state is still valid (not null)
      state.whenData((currentState) {
        _showLevelCompletion();
      });
    });
  }

  void _showLevelCompletion() {
    state.whenData((currentState) {
      state = AsyncValue.data(currentState.copyWith(showLevelCompletion: true));
    });
  }

  bool _isValidSelection(WordSearchSelection lastSelection, int row, int col) {
    final lastRow = lastSelection.endRow;
    final lastCol = lastSelection.endCol;
    
    // Check if the new cell is adjacent to the last cell
    final rowDiff = (row - lastRow).abs();
    final colDiff = (col - lastCol).abs();
    
    return (rowDiff <= 1 && colDiff <= 1) && !(rowDiff == 0 && colDiff == 0);
  }

  String _getSelectedWord(WordSearch puzzle, WordSearchSelection selection) {
    final startRow = selection.startRow;
    final startCol = selection.startCol;
    final endRow = selection.endRow;
    final endCol = selection.endCol;
    
    // Determine direction
    final rowDiff = endRow - startRow;
    final colDiff = endCol - startCol;
    
    if (rowDiff == 0 && colDiff != 0) {
      // Horizontal
      final word = StringBuffer();
      final start = colDiff > 0 ? startCol : endCol;
      final end = colDiff > 0 ? endCol : startCol;
      
      for (int col = start; col <= end; col++) {
        word.write(puzzle.grid[startRow][col]);
      }
      return word.toString();
    } else if (colDiff == 0 && rowDiff != 0) {
      // Vertical
      final word = StringBuffer();
      final start = rowDiff > 0 ? startRow : endRow;
      final end = rowDiff > 0 ? endRow : startRow;
      
      for (int row = start; row <= end; row++) {
        word.write(puzzle.grid[row][startCol]);
      }
      return word.toString();
    } else if (rowDiff != 0 && colDiff != 0 && rowDiff.abs() == colDiff.abs()) {
      // Diagonal
      final word = StringBuffer();
      final rowStep = rowDiff > 0 ? 1 : -1;
      final colStep = colDiff > 0 ? 1 : -1;
      
      int row = startRow;
      int col = startCol;
      
      while (row != endRow + rowStep && col != endCol + colStep) {
        word.write(puzzle.grid[row][col]);
        row += rowStep;
        col += colStep;
      }
      return word.toString();
    }
    
    return '';
  }

  int _findWordIndex(List<WordSearchWord> words, String selectedWord, WordSearchSelection selection) {
    for (int i = 0; i < words.length; i++) {
      final word = words[i];
      if (word.word.toUpperCase() == selectedWord.toUpperCase() &&
          word.startRow == selection.startRow &&
          word.startCol == selection.startCol &&
          word.endRow == selection.endRow &&
          word.endCol == selection.endCol) {
        return i;
      }
    }
    return -1;
  }
}
