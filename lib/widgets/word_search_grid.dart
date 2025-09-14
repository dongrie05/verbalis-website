import 'package:flutter/material.dart';
import 'package:verbalis/core/models/word_search.dart';

class WordSearchGrid extends StatefulWidget {
  final WordSearch puzzle;
  final List<int> foundWordIndexes;
  final List<WordSearchSelection> selections;
  final bool isCompleted;
  final Function(int row, int col) onCellTap;
  final VoidCallback onSelectionComplete;

  const WordSearchGrid({
    super.key,
    required this.puzzle,
    required this.foundWordIndexes,
    required this.selections,
    this.isCompleted = false,
    required this.onCellTap,
    required this.onSelectionComplete,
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
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          decoration: BoxDecoration(
            color: widget.isCompleted 
                ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                : colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.isCompleted 
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.3),
              width: widget.isCompleted ? 2 : 1,
            ),
            boxShadow: widget.isCompleted ? [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ] : null,
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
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
                    
                    return _buildCell(row, col, letter);
                  },
                ),
              ),
              
              // Level completed overlay
              if (widget.isCompleted)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: colorScheme.onPrimary,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Nível Completado!',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int row, int col, String letter) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final isSelected = _isCellSelected(row, col);
    final isInFoundWord = _isCellInFoundWord(row, col);
    final isInSelection = _isCellInCurrentSelection(row, col);
    
    Color backgroundColor;
    Color textColor;
    Color borderColor;
    
    if (isInFoundWord) {
      backgroundColor = colorScheme.primary.withValues(alpha: 0.3);
      textColor = colorScheme.primary;
      borderColor = colorScheme.primary;
    } else if (isInSelection) {
      backgroundColor = colorScheme.primaryContainer.withValues(alpha: 0.5);
      textColor = colorScheme.onPrimaryContainer;
      borderColor = colorScheme.primary;
    } else if (isSelected) {
      backgroundColor = colorScheme.primaryContainer.withValues(alpha: 0.3);
      textColor = colorScheme.onPrimaryContainer;
      borderColor = colorScheme.primary.withValues(alpha: 0.5);
    } else {
      backgroundColor = colorScheme.surface;
      textColor = colorScheme.onSurface;
      borderColor = colorScheme.outline.withValues(alpha: 0.3);
    }
    
    return GestureDetector(
      onTap: () => widget.onCellTap(row, col),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Center(
          child: Text(
            letter,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  bool _isCellSelected(int row, int col) {
    return widget.selections.any((selection) =>
        row >= selection.startRow &&
        row <= selection.endRow &&
        col >= selection.startCol &&
        col <= selection.endCol);
  }

  bool _isCellInFoundWord(int row, int col) {
    for (int wordIndex in widget.foundWordIndexes) {
      final word = widget.puzzle.words[wordIndex];
      if (_isCellInWordRange(row, col, word)) {
        return true;
      }
    }
    return false;
  }

  bool _isCellInCurrentSelection(int row, int col) {
    if (widget.selections.isEmpty) return false;
    
    final lastSelection = widget.selections.last;
    return row >= lastSelection.startRow &&
        row <= lastSelection.endRow &&
        col >= lastSelection.startCol &&
        col <= lastSelection.endCol;
  }

  bool _isCellInWordRange(int row, int col, WordSearchWord word) {
    final minRow = word.startRow < word.endRow ? word.startRow : word.endRow;
    final maxRow = word.startRow > word.endRow ? word.startRow : word.endRow;
    final minCol = word.startCol < word.endCol ? word.startCol : word.endCol;
    final maxCol = word.startCol > word.endCol ? word.startCol : word.endCol;
    
    return row >= minRow && row <= maxRow && col >= minCol && col <= maxCol;
  }
}