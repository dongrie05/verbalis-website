import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

import 'package:verbalis/core/models/word_search.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/core/usecases/word_search_generator.dart';

final wordSearchControllerProvider = StateNotifierProvider<WordSearchController, AsyncValue<WordSearchState>>((ref) {
  return WordSearchController(ref);
});

class WordSearchController extends StateNotifier<AsyncValue<WordSearchState>> {
  final Ref _ref;
  Timer? _completionTimer;
  bool _isDisposed = false;
  
  WordSearchController(this._ref) : super(const AsyncValue.loading()) {
    _loadCurrentLevel();
  }

  @override
  void dispose() {
    _completionTimer?.cancel();
    _isDisposed = true;
    super.dispose();
  }

  Future<void> _loadCurrentLevel() async {
    try {
      final settings = _ref.read(settingsProvider);
      // Use dedicated word search progress
      final currentLevel = settings.wordSearchLevel;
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
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
      final newSelections = List<WordSearchSelection>.from(currentState.selections);
      
      // Start a new selection
      newSelections.add(WordSearchSelection(
        startRow: row,
        startCol: col,
        endRow: row,
        endCol: col,
      ));
      
      state = AsyncValue.data(currentState.copyWith(selections: newSelections));
    });
  }

  void selectWordRange(int startRow, int startCol, int endRow, int endCol) {
    state.whenData((currentState) {
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
      final newSelections = List<WordSearchSelection>.from(currentState.selections);
      
      // Add the complete word selection
      newSelections.add(WordSearchSelection(
        startRow: startRow,
        startCol: startCol,
        endRow: endRow,
        endCol: endCol,
      ));
      
      state = AsyncValue.data(currentState.copyWith(selections: newSelections));
    });
  }

  void selectCellWithEnd(int startRow, int startCol, int endRow, int endCol) {
    state.whenData((currentState) {
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
      final newSelections = List<WordSearchSelection>.from(currentState.selections);
      
      // Update the last selection with the end position
      if (newSelections.isNotEmpty) {
        newSelections[newSelections.length - 1] = WordSearchSelection(
          startRow: startRow,
          startCol: startCol,
          endRow: endRow,
          endCol: endCol,
        );
      } else {
        newSelections.add(WordSearchSelection(
          startRow: startRow,
          startCol: startCol,
          endRow: endRow,
          endCol: endCol,
        ));
      }
      
      state = AsyncValue.data(currentState.copyWith(selections: newSelections));
    });
  }

  void selectWord(int startRow, int startCol, int endRow, int endCol) {
    state.whenData((currentState) {
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
      final newSelections = List<WordSearchSelection>.from(currentState.selections);
      
      // Add the word selection
      newSelections.add(WordSearchSelection(
        startRow: startRow,
        startCol: startCol,
        endRow: endRow,
        endCol: endCol,
      ));
      
      state = AsyncValue.data(currentState.copyWith(selections: newSelections));
    });
  }

  void updateSelection(int startRow, int startCol, int endRow, int endCol) {
    state.whenData((currentState) {
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
      final newSelections = List<WordSearchSelection>.from(currentState.selections);
      
      if (newSelections.isNotEmpty) {
        // Update the last selection
        newSelections[newSelections.length - 1] = WordSearchSelection(
          startRow: startRow,
          startCol: startCol,
          endRow: endRow,
          endCol: endCol,
        );
        
        state = AsyncValue.data(currentState.copyWith(selections: newSelections));
      }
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
        // Word found! - FORCE UPDATE STATE
        final newFoundWords = List<int>.from(currentState.foundWordIndexes)..add(wordIndex);
        final isCompleted = newFoundWords.length == currentState.puzzle.words.length;
        
        // Force state update with explicit copy
        state = AsyncValue.data(WordSearchState(
          puzzle: currentState.puzzle,
          foundWordIndexes: newFoundWords,
          selections: [], // Clear selections after successful find
          isCompleted: isCompleted,
          showLevelCompletion: currentState.showLevelCompletion,
        ));
        
        if (isCompleted) {
          _startCompletionProcess();
        }
      } else {
        // Wrong word - show feedback and clear selection
        clearSelection();
      }
    });
  }

  void forceSelectWord(int startRow, int startCol, int endRow, int endCol) {
    state.whenData((currentState) {
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
      final selectedWord = _getSelectedWord(currentState.puzzle, WordSearchSelection(
        startRow: startRow,
        startCol: startCol,
        endRow: endRow,
        endCol: endCol,
      ));
      
      if (selectedWord.isEmpty) return;
      
      // Check if this word matches any of the puzzle words
      final wordIndex = _findWordIndex(currentState.puzzle.words, selectedWord, WordSearchSelection(
        startRow: startRow,
        startCol: startCol,
        endRow: endRow,
        endCol: endCol,
      ));
      
      if (wordIndex != -1 && !currentState.foundWordIndexes.contains(wordIndex)) {
        // Word found! - FORCE UPDATE STATE
        final newFoundWords = List<int>.from(currentState.foundWordIndexes)..add(wordIndex);
        final isCompleted = newFoundWords.length == currentState.puzzle.words.length;
        
        // Force state update with explicit copy
        state = AsyncValue.data(WordSearchState(
          puzzle: currentState.puzzle,
          foundWordIndexes: newFoundWords,
          selections: [], // Clear selections after successful find
          isCompleted: isCompleted,
          showLevelCompletion: currentState.showLevelCompletion,
        ));
        
        if (isCompleted) {
          _startCompletionProcess();
        }
      }
    });
  }

  void submitWordSelection(int startRow, int startCol, int endRow, int endCol) {
    state.whenData((currentState) {
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
      final selection = WordSearchSelection(
        startRow: startRow,
        startCol: startCol,
        endRow: endRow,
        endCol: endCol,
      );
      
      final selectedWord = _getSelectedWord(currentState.puzzle, selection);
      
      if (selectedWord.isEmpty) {
        return;
      }
      
      // Check if this word matches any of the puzzle words
      final wordIndex = _findWordIndex(currentState.puzzle.words, selectedWord, selection);
      
      if (wordIndex != -1 && !currentState.foundWordIndexes.contains(wordIndex)) {
        // Word found!
        final newFoundWords = List<int>.from(currentState.foundWordIndexes)..add(wordIndex);
        final isCompleted = newFoundWords.length == currentState.puzzle.words.length;
        
        print('DEBUG: submitWordSelection - Word found! isCompleted: $isCompleted, foundWords: ${newFoundWords.length}/${currentState.puzzle.words.length}');
        
        state = AsyncValue.data(currentState.copyWith(
          foundWordIndexes: newFoundWords,
          selections: [],
          isCompleted: isCompleted,
        ));
        
        if (isCompleted) {
          print('DEBUG: submitWordSelection - Level completed! Starting completion process');
          _startCompletionProcess();
        }
      } else {
        // Wrong word - show feedback
        // Could add haptic feedback or visual feedback here
      }
    });
  }

  void useHint() {
    state.whenData((currentState) {
      if (currentState.isCompleted || currentState.showLevelCompletion) return;
      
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
      // Progress for word search stored separately
      _ref.read(settingsProvider.notifier).setWordSearchLevel(nextLevel);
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
      _ref.read(settingsProvider.notifier).setWordSearchLevel(nextLevel);
    });
  }

  void _startCompletionProcess() {
    print('DEBUG: _startCompletionProcess called - staying on page');
    
    // Update level first
    _finishLevel();
    
    // Schedule a short, safe delay to let the final highlight be visible
    _completionTimer?.cancel();
    _completionTimer = Timer(const Duration(milliseconds: 800), () {
      if (_isDisposed) return;
      print('DEBUG: Timer completed - showing level completion');
      _showLevelCompletion();
    });
  }

  void _showLevelCompletion() {
    print('DEBUG: _showLevelCompletion called');
    final currentState = state.value;
    if (currentState != null) {
      print('DEBUG: Setting showLevelCompletion to true');
      final newState = currentState.copyWith(showLevelCompletion: true);
      print('DEBUG: New state - showLevelCompletion: ${newState.showLevelCompletion}');
      
      // Force state update with explicit new instance
      state = AsyncValue.data(WordSearchState(
        puzzle: newState.puzzle,
        foundWordIndexes: newState.foundWordIndexes,
        selections: newState.selections,
        isCompleted: newState.isCompleted,
        showLevelCompletion: true, // Force true
        hintsUsed: newState.hintsUsed,
      ));
      
      print('DEBUG: State updated to: ${state.value}');
    } else {
      print('DEBUG: ERROR - currentState is null!');
    }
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
      
      // Check if the word matches (case insensitive)
      if (word.word.toUpperCase() == selectedWord.toUpperCase()) {
        // Check if the selection matches the word position (in any direction)
        // Normalize both word and selection positions
        final wordStartRow = word.startRow < word.endRow ? word.startRow : word.endRow;
        final wordEndRow = word.startRow > word.endRow ? word.startRow : word.endRow;
        final wordStartCol = word.startCol < word.endCol ? word.startCol : word.endCol;
        final wordEndCol = word.startCol > word.endCol ? word.startCol : word.endCol;
        
        final selStartRow = selection.startRow < selection.endRow ? selection.startRow : selection.endRow;
        final selEndRow = selection.startRow > selection.endRow ? selection.startRow : selection.endRow;
        final selStartCol = selection.startCol < selection.endCol ? selection.startCol : selection.endCol;
        final selEndCol = selection.startCol > selection.endCol ? selection.startCol : selection.endCol;
        
        // Check if the selection matches the word position
        if (wordStartRow == selStartRow && wordEndRow == selEndRow &&
            wordStartCol == selStartCol && wordEndCol == selEndCol) {
          return i;
        }
        
        // Also check if the selection is in the reverse direction
        if (wordStartRow == selEndRow && wordEndRow == selStartRow &&
            wordStartCol == selEndCol && wordEndCol == selStartCol) {
          return i;
        }
      }
    }
    return -1;
  }
}
