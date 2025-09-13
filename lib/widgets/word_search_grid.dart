import 'package:flutter/material.dart';
import 'package:verbalis/core/models/word_search.dart';

class WordSearchGrid extends StatefulWidget {
  final WordSearch puzzle;
  final List<int> foundWordIndexes;
  final List<WordSearchSelection> selections;
  final Function(int row, int col) onCellTap;
  final VoidCallback onSelectionComplete;

  const WordSearchGrid({
    super.key,
    required this.puzzle,
    required this.foundWordIndexes,
    required this.selections,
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
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Padding(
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
      onTap: () {
        widget.onCellTap(row, col);
        
        // Auto-submit if selection is complete
        if (widget.selections.isNotEmpty) {
          final selection = widget.selections.last;
          if (selection.startRow != selection.endRow || 
              selection.startCol != selection.endCol) {
            Future.delayed(const Duration(milliseconds: 500), () {
              widget.onSelectionComplete();
            });
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: borderColor,
            width: isSelected || isInSelection ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            letter,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: textColor,
              fontWeight: isInFoundWord ? FontWeight.bold : FontWeight.normal,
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
    
    return row >= minRow &&
        row <= maxRow &&
        col >= minCol &&
        col <= maxCol;
  }
}
