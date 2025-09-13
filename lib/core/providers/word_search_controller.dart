import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:verbalis/core/models/word_search_puzzle.dart';
import 'package:verbalis/core/usecases/word_search_generator.dart';

final wordSearchControllerProvider = StateNotifierProvider<WordSearchController, AsyncValue<WordSearchState>>((ref) {
  return WordSearchController();
});

class WordSearchController extends StateNotifier<AsyncValue<WordSearchState>> {
  WordSearchController() : super(const AsyncValue.loading());

  Future<void> loadLevel(int level) async {
    state = const AsyncValue.loading();
    
    try {
      final puzzle = WordSearchGenerator.generatePuzzle(level);
      final selectedCells = List.generate(
        puzzle.gridSize,
        (i) => List.generate(puzzle.gridSize, (j) => false),
      );
      
      final initialState = WordSearchState(
        puzzle: puzzle,
        foundWords: [],
        selectedCells: selectedCells,
        startRow: -1,
        startCol: -1,
        isSelecting: false,
        errors: 0,
        isCompleted: false,
      );
      
      state = AsyncValue.data(initialState);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void startSelection(int row, int col) {
    final current = state.value;
    if (current == null || current.isCompleted) return;

    final newSelectedCells = current.selectedCells.map((row) => List<bool>.from(row)).toList();
    newSelectedCells[row][col] = true;

      this.state = AsyncValue.data(current.copyWith(
        selectedCells: newSelectedCells,
        startRow: row,
        startCol: col,
        isSelecting: true,
      ));
  }

  void updateSelection(int row, int col) {
    final current = state.value;
    if (current == null || !current.isSelecting || current.isCompleted) return;

    final newSelectedCells = current.selectedCells.map((row) => List<bool>.from(row)).toList();
    
    // Clear previous selection
    for (int i = 0; i < newSelectedCells.length; i++) {
      for (int j = 0; j < newSelectedCells[i].length; j++) {
        newSelectedCells[i][j] = false;
      }
    }
    
    // Select cells from start to current position
    _selectCellsInLine(
      newSelectedCells,
      current.startRow,
      current.startCol,
      row,
      col,
    );

    this.state = AsyncValue.data(current.copyWith(
      selectedCells: newSelectedCells,
    ));
  }

  void endSelection() {
    final current = state.value;
    if (current == null || !current.isSelecting || current.isCompleted) return;

    // Check if selection matches any word
    final selectedWord = _getSelectedWord(current);
    if (selectedWord != null) {
      _checkWordMatch(current, selectedWord);
    } else {
      // Clear selection if no valid word
      final newSelectedCells = current.selectedCells.map((row) => List<bool>.from(row)).toList();
      for (int i = 0; i < newSelectedCells.length; i++) {
        for (int j = 0; j < newSelectedCells[i].length; j++) {
          newSelectedCells[i][j] = false;
        }
      }
      
      state = AsyncValue.data(current.copyWith(
        selectedCells: newSelectedCells,
        isSelecting: false,
        startRow: -1,
        startCol: -1,
      ));
    }
  }

  void clearSelection() {
    final current = state.value;
    if (current == null || current.isCompleted) return;

    final newSelectedCells = current.selectedCells.map((row) => List<bool>.from(row)).toList();
    for (int i = 0; i < newSelectedCells.length; i++) {
      for (int j = 0; j < newSelectedCells[i].length; j++) {
        newSelectedCells[i][j] = false;
      }
    }

    state = AsyncValue.data(current.copyWith(
      selectedCells: newSelectedCells,
      isSelecting: false,
      startRow: -1,
      startCol: -1,
    ));
  }

  String? _getSelectedWord(WordSearchState state) {
    final selectedPositions = <List<int>>[];
    
    for (int i = 0; i < state.selectedCells.length; i++) {
      for (int j = 0; j < state.selectedCells[i].length; j++) {
        if (state.selectedCells[i][j]) {
          selectedPositions.add([i, j]);
        }
      }
    }
    
    if (selectedPositions.length < 3) return null;
    
    // Sort positions to get the word in correct order
    selectedPositions.sort((a, b) {
      if (a[0] != b[0]) return a[0].compareTo(b[0]);
      return a[1].compareTo(b[1]);
    });
    
    final word = selectedPositions
        .map((pos) => state.puzzle.grid[pos[0]][pos[1]])
        .join('');
    
    return word;
  }

  void _checkWordMatch(WordSearchState state, String selectedWord) {
    final matchingWord = state.puzzle.words.firstWhere(
      (word) => word.word == selectedWord && !word.isFound,
      orElse: () => WordSearchWord(
        word: '',
        startRow: 0,
        startCol: 0,
        endRow: 0,
        endCol: 0,
        direction: WordSearchDirection.horizontal,
      ),
    );
    
    if (matchingWord.word.isNotEmpty) {
      // Word found!
      final newFoundWords = List<WordSearchWord>.from(state.foundWords);
      newFoundWords.add(matchingWord.copyWith(isFound: true));
      
      final newState = state.copyWith(
        foundWords: newFoundWords,
        selectedCells: List.generate(
          state.puzzle.gridSize,
          (i) => List.generate(state.puzzle.gridSize, (j) => false),
        ),
        isSelecting: false,
        startRow: -1,
        startCol: -1,
      );
      
      // Check if puzzle is completed
      if (newFoundWords.length == state.puzzle.words.length) {
        _finishPuzzle(newState);
      } else {
        state = AsyncValue.data(newState);
      }
    } else {
      // Wrong word
      final newState = state.copyWith(
        selectedCells: List.generate(
          state.puzzle.gridSize,
          (i) => List.generate(state.puzzle.gridSize, (j) => false),
        ),
        isSelecting: false,
        startRow: -1,
        startCol: -1,
        errors: state.errors + 1,
      );
      
      state = AsyncValue.data(newState);
    }
  }

  void _selectCellsInLine(
    List<List<bool>> selectedCells,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
  ) {
    final rowDiff = endRow - startRow;
    final colDiff = endCol - startCol;
    
    // Determine direction
    int rowStep = 0;
    int colStep = 0;
    
    if (rowDiff != 0) rowStep = rowDiff > 0 ? 1 : -1;
    if (colDiff != 0) colStep = colDiff > 0 ? 1 : -1;
    
    // Select cells in line
    int currentRow = startRow;
    int currentCol = startCol;
    
    while (currentRow != endRow || currentCol != endCol) {
      selectedCells[currentRow][currentCol] = true;
      currentRow += rowStep;
      currentCol += colStep;
    }
    selectedCells[endRow][endCol] = true;
  }

  void _finishPuzzle(WordSearchState state) {
    final completedState = state.copyWith(
      isCompleted: true,
      showLevelCompletion: true,
    );
    
    this.state = AsyncValue.data(completedState);
  }

  void hideLevelCompletion() {
    final current = state.value;
    if (current != null) {
      final updated = current.copyWith(showLevelCompletion: false);
      state = AsyncValue.data(updated);
    }
  }

  Future<void> nextLevel() async {
    final current = state.value;
    if (current != null) {
      await loadLevel(current.puzzle.level + 1);
    }
  }
}
