import 'package:flutter/material.dart';
import 'package:verbalis/core/models/word_search_puzzle.dart';

class WordSearchGrid extends StatefulWidget {
  final WordSearchPuzzle puzzle;
  final List<List<bool>> selectedCells;
  final List<WordSearchWord> foundWords;
  final Function(int row, int col) onCellTap;
  final Function(int row, int col) onCellLongPress;
  final VoidCallback onSelectionEnd;

  const WordSearchGrid({
    super.key,
    required this.puzzle,
    required this.selectedCells,
    required this.foundWords,
    required this.onCellTap,
    required this.onCellLongPress,
    required this.onSelectionEnd,
  });

  @override
  State<WordSearchGrid> createState() => _WordSearchGridState();
}

class _WordSearchGridState extends State<WordSearchGrid> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.puzzle.gridSize,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: widget.puzzle.gridSize * widget.puzzle.gridSize,
          itemBuilder: (context, index) {
            final row = index ~/ widget.puzzle.gridSize;
            final col = index % widget.puzzle.gridSize;
            final letter = widget.puzzle.grid[row][col];
            final isSelected = widget.selectedCells[row][col];
            final isFound = _isCellInFoundWord(row, col);
            
            return GestureDetector(
              onTap: () => widget.onCellTap(row, col),
              onLongPressStart: (_) => widget.onCellLongPress(row, col),
              onLongPressEnd: (_) => widget.onSelectionEnd(),
              child: Container(
                decoration: BoxDecoration(
                  color: _getCellColor(isSelected, isFound, colorScheme),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _getCellBorderColor(isSelected, isFound, colorScheme),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: _getCellTextColor(isSelected, isFound, colorScheme),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  bool _isCellInFoundWord(int row, int col) {
    for (final foundWord in widget.foundWords) {
      if (_isCellInWord(row, col, foundWord)) {
        return true;
      }
    }
    return false;
  }

  bool _isCellInWord(int row, int col, WordSearchWord word) {
    final rowDiff = word.endRow - word.startRow;
    final colDiff = word.endCol - word.startCol;
    
    int rowStep = 0;
    int colStep = 0;
    
    if (rowDiff != 0) rowStep = rowDiff > 0 ? 1 : -1;
    if (colDiff != 0) colStep = colDiff > 0 ? 1 : -1;
    
    int currentRow = word.startRow;
    int currentCol = word.startCol;
    
    while (currentRow != word.endRow || currentCol != word.endCol) {
      if (currentRow == row && currentCol == col) {
        return true;
      }
      currentRow += rowStep;
      currentCol += colStep;
    }
    
    return currentRow == row && currentCol == col;
  }

  Color _getCellColor(bool isSelected, bool isFound, ColorScheme colorScheme) {
    if (isFound) {
      return colorScheme.primaryContainer.withValues(alpha: 0.5);
    } else if (isSelected) {
      return colorScheme.primary.withValues(alpha: 0.3);
    } else {
      return colorScheme.surface;
    }
  }

  Color _getCellBorderColor(bool isSelected, bool isFound, ColorScheme colorScheme) {
    if (isFound) {
      return colorScheme.primary;
    } else if (isSelected) {
      return colorScheme.primary;
    } else {
      return colorScheme.outline.withValues(alpha: 0.3);
    }
  }

  Color _getCellTextColor(bool isSelected, bool isFound, ColorScheme colorScheme) {
    if (isFound) {
      return colorScheme.primary;
    } else if (isSelected) {
      return colorScheme.primary;
    } else {
      return colorScheme.onSurface;
    }
  }
}
