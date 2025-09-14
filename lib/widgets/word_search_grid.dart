import 'package:flutter/material.dart';
import 'package:verbalis/core/models/word_search.dart';

class WordSearchGrid extends StatefulWidget {
  final WordSearch puzzle;
  final List<int> foundWordIndexes;
  final List<WordSearchSelection> selections;
  final Function(int row, int col) onCellTap;
  final VoidCallback onSelectionComplete;
  // New: callback with the full selected range (start -> end)
  final Function(int startRow, int startCol, int endRow, int endCol)
      onRangeSelected;

  const WordSearchGrid({
    super.key,
    required this.puzzle,
    required this.foundWordIndexes,
    required this.selections,
    required this.onCellTap,
    required this.onSelectionComplete,
    required this.onRangeSelected,
  });

  @override
  State<WordSearchGrid> createState() => _WordSearchGridState();
}

class _WordSearchGridState extends State<WordSearchGrid> {
  int? _dragStartRow;
  int? _dragStartCol;
  int? _dragEndRow;
  int? _dragEndCol;
  bool _isDragging = false;

  // Colors for different word selections
  final List<Color> _selectionColors = [
    Colors.pink,
    Colors.orange,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.cyan,
    Colors.amber,
    Colors.red,
    Colors.teal,
    Colors.indigo,
  ];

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
            child: GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: CustomPaint(
                painter: WordSearchPainter(
                  puzzle: widget.puzzle,
                  foundWordIndexes: widget.foundWordIndexes,
                  selections: widget.selections,
                  dragStartRow: _dragStartRow,
                  dragStartCol: _dragStartCol,
                  dragEndRow: _dragEndRow,
                  dragEndCol: _dragEndCol,
                  isDragging: _isDragging,
                  selectionColors: _selectionColors,
                ),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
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
        ),
      ),
    );
  }

  Widget _buildCell(int row, int col, String letter) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final isInFoundWord = _isCellInFoundWord(row, col);
    final isInDragSelection = _isCellInDragSelection(row, col);
    
    Color textColor;
    
    if (isInFoundWord) {
      textColor = Colors.white; // White text for found words
    } else if (isInDragSelection) {
      textColor = Colors.white; // White text for drag selection
    } else {
      textColor = colorScheme.onSurface;
    }
    
    return GestureDetector(
      onTap: () {
        widget.onCellTap(row, col);
      },
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Center(
          child: Text(
            letter,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: textColor,
              fontWeight: (isInFoundWord || isInDragSelection) ? FontWeight.bold : FontWeight.normal,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }

  void _onPanStart(DragStartDetails details) {
    final RenderBox box = context.findRenderObject() as RenderBox;
    final Offset localPosition = box.globalToLocal(details.globalPosition);
    
    // Account for padding (8px on each side = 16px total)
    final padding = 8.0;
    final availableWidth = box.size.width - (padding * 2);
    final cellSize = availableWidth / widget.puzzle.gridSize;
    
    // Calculate row and col with proper offset and add tolerance
    final row = ((localPosition.dy - padding) / cellSize).floor();
    final col = ((localPosition.dx - padding) / cellSize).floor();
    
    // Add tolerance for edge cases (first letter selection)
    final adjustedRow = row.clamp(0, widget.puzzle.gridSize - 1);
    final adjustedCol = col.clamp(0, widget.puzzle.gridSize - 1);
    
    if (adjustedRow >= 0 && adjustedRow < widget.puzzle.gridSize && 
        adjustedCol >= 0 && adjustedCol < widget.puzzle.gridSize) {
      setState(() {
        _dragStartRow = adjustedRow;
        _dragStartCol = adjustedCol;
        _dragEndRow = adjustedRow;
        _dragEndCol = adjustedCol;
        _isDragging = true;
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    
    final RenderBox box = context.findRenderObject() as RenderBox;
    final Offset localPosition = box.globalToLocal(details.globalPosition);
    
    // Account for padding (8px on each side = 16px total)
    final padding = 8.0;
    final availableWidth = box.size.width - (padding * 2);
    final cellSize = availableWidth / widget.puzzle.gridSize;
    
    // Calculate row and col with proper offset and add tolerance
    final row = ((localPosition.dy - padding) / cellSize).floor();
    final col = ((localPosition.dx - padding) / cellSize).floor();
    
    // Add tolerance for edge cases
    final adjustedRow = row.clamp(0, widget.puzzle.gridSize - 1);
    final adjustedCol = col.clamp(0, widget.puzzle.gridSize - 1);
    
    if (adjustedRow >= 0 && adjustedRow < widget.puzzle.gridSize && 
        adjustedCol >= 0 && adjustedCol < widget.puzzle.gridSize) {
      setState(() {
        _dragEndRow = adjustedRow;
        _dragEndCol = adjustedCol;
      });
      
      // Update the selection in real-time and validate
      if (_dragStartRow != null && _dragStartCol != null) {
        _validateCurrentSelection();
      }
    }
  }

  void _validateCurrentSelection() {
    if (_dragStartRow == null || _dragStartCol == null || 
        _dragEndRow == null || _dragEndCol == null) {
      return;
    }
    
    final startRow = _dragStartRow!;
    final startCol = _dragStartCol!;
    final endRow = _dragEndRow!;
    final endCol = _dragEndCol!;
    
    // Only validate if we have a meaningful selection
    if (startRow != endRow || startCol != endCol) {
      final selectedWord = _getSelectedWord(startRow, startCol, endRow, endCol);
      
      if (selectedWord.isNotEmpty) {
        // Check if this word matches any of the puzzle words
        final wordIndex = _findWordIndex(selectedWord, startRow, startCol, endRow, endCol);
        
        if (wordIndex != -1 && !widget.foundWordIndexes.contains(wordIndex)) {
          // Report the full range to the controller/page for authoritative validation
          widget.onRangeSelected(startRow, startCol, endRow, endCol);
        }
      }
    }
  }

  void _forceSelectWord(int startRow, int startCol, int endRow, int endCol) {
    // Call the controller's forceSelectWord method directly
    widget.onCellTap(startRow, startCol);
    Future.delayed(const Duration(milliseconds: 50), () {
      widget.onSelectionComplete();
    });
  }

  String _getSelectedWord(int startRow, int startCol, int endRow, int endCol) {
    // Determine direction
    final rowDiff = endRow - startRow;
    final colDiff = endCol - startCol;
    
    if (rowDiff == 0 && colDiff != 0) {
      // Horizontal
      final word = StringBuffer();
      final start = colDiff > 0 ? startCol : endCol;
      final end = colDiff > 0 ? endCol : startCol;
      
      for (int col = start; col <= end; col++) {
        word.write(widget.puzzle.grid[startRow][col]);
      }
      return word.toString();
    } else if (colDiff == 0 && rowDiff != 0) {
      // Vertical
      final word = StringBuffer();
      final start = rowDiff > 0 ? startRow : endRow;
      final end = rowDiff > 0 ? endRow : startRow;
      
      for (int row = start; row <= end; row++) {
        word.write(widget.puzzle.grid[row][startCol]);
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
        word.write(widget.puzzle.grid[row][col]);
        row += rowStep;
        col += colStep;
      }
      return word.toString();
    }
    
    return '';
  }

  int _findWordIndex(String selectedWord, int startRow, int startCol, int endRow, int endCol) {
    for (int i = 0; i < widget.puzzle.words.length; i++) {
      final word = widget.puzzle.words[i];
      
      // Check if the word matches (case insensitive)
      if (word.word.toUpperCase() == selectedWord.toUpperCase()) {
        // Check if the selection matches the word position (in any direction)
        final wordStartRow = word.startRow < word.endRow ? word.startRow : word.endRow;
        final wordEndRow = word.startRow > word.endRow ? word.startRow : word.endRow;
        final wordStartCol = word.startCol < word.endCol ? word.startCol : word.endCol;
        final wordEndCol = word.startCol > word.endCol ? word.startCol : word.endCol;
        
        final selStartRow = startRow < endRow ? startRow : endRow;
        final selEndRow = startRow > endRow ? startRow : endRow;
        final selStartCol = startCol < endCol ? startCol : endCol;
        final selEndCol = startCol > endCol ? startCol : endCol;
        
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

  void _onPanEnd(DragEndDetails details) {
    if (!_isDragging) return;
    
    setState(() {
      _isDragging = false;
    });
    
    // Submit selection if it's valid
    if (_dragStartRow != null && _dragStartCol != null && 
        _dragEndRow != null && _dragEndCol != null) {
      // Create a proper selection from start to end
      final startRow = _dragStartRow!;
      final startCol = _dragStartCol!;
      final endRow = _dragEndRow!;
      final endCol = _dragEndCol!;
      
      // Only submit if we have a meaningful selection (not just a single cell)
      if (startRow != endRow || startCol != endCol) {
        // FORCE VALIDATE AND SELECT WORD
        final selectedWord = _getSelectedWord(startRow, startCol, endRow, endCol);
        
        if (selectedWord.isNotEmpty) {
          final wordIndex = _findWordIndex(selectedWord, startRow, startCol, endRow, endCol);
          if (wordIndex != -1 && !widget.foundWordIndexes.contains(wordIndex)) {
            // Report the full range to the controller/page for authoritative validation
            widget.onRangeSelected(startRow, startCol, endRow, endCol);
          }
        }
      }
    }
    
    // Reset drag state
    _dragStartRow = null;
    _dragStartCol = null;
    _dragEndRow = null;
    _dragEndCol = null;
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

  bool _isCellInDragSelection(int row, int col) {
    if (_dragStartRow == null || _dragEndRow == null) return false;
    
    final minRow = _dragStartRow! < _dragEndRow! ? _dragStartRow! : _dragEndRow!;
    final maxRow = _dragStartRow! > _dragEndRow! ? _dragStartRow! : _dragEndRow!;
    final minCol = _dragStartCol! < _dragEndCol! ? _dragStartCol! : _dragEndCol!;
    final maxCol = _dragStartCol! > _dragEndCol! ? _dragStartCol! : _dragEndCol!;
    
    return row >= minRow && row <= maxRow && col >= minCol && col <= maxCol;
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

class WordSearchPainter extends CustomPainter {
  final WordSearch puzzle;
  final List<int> foundWordIndexes;
  final List<WordSearchSelection> selections;
  final int? dragStartRow;
  final int? dragStartCol;
  final int? dragEndRow;
  final int? dragEndCol;
  final bool isDragging;
  final List<Color> selectionColors;

  WordSearchPainter({
    required this.puzzle,
    required this.foundWordIndexes,
    required this.selections,
    this.dragStartRow,
    this.dragStartCol,
    this.dragEndRow,
    this.dragEndCol,
    required this.isDragging,
    required this.selectionColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = (size.width - 16) / puzzle.gridSize;
    final padding = 8.0;

    // Draw selection bars for found words
    for (int i = 0; i < foundWordIndexes.length; i++) {
      final wordIndex = foundWordIndexes[i];
      final word = puzzle.words[wordIndex];
      final color = selectionColors[i % selectionColors.length];
      
      _drawSelectionBar(
        canvas,
        word.startRow,
        word.startCol,
        word.endRow,
        word.endCol,
        cellSize,
        padding,
        color,
      );
    }

    // Draw selection bars for current selections
    for (int i = 0; i < selections.length; i++) {
      final selection = selections[i];
      final color = selectionColors[(foundWordIndexes.length + i) % selectionColors.length];
      
      _drawSelectionBar(
        canvas,
        selection.startRow,
        selection.startCol,
        selection.endRow,
        selection.endCol,
        cellSize,
        padding,
        color,
      );
    }

    // Draw drag selection
    if (isDragging && 
        dragStartRow != null && dragStartCol != null && 
        dragEndRow != null && dragEndCol != null) {
      final color = selectionColors[(foundWordIndexes.length + selections.length) % selectionColors.length];
      
      _drawSelectionBar(
        canvas,
        dragStartRow!,
        dragStartCol!,
        dragEndRow!,
        dragEndCol!,
        cellSize,
        padding,
        color.withValues(alpha: 0.7),
      );
    }
  }

  void _drawSelectionBar(
    Canvas canvas,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
    double cellSize,
    double padding,
    Color color,
  ) {
    // Draw an even thicker background line for maximum visibility
    final backgroundPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 35.0  // Even thicker background
      ..strokeCap = StrokeCap.round;

    // Draw the main selection line - extremely thick and centered
    final paint = Paint()
      ..color = color
      ..strokeWidth = 28.0  // Much thicker main line
      ..strokeCap = StrokeCap.round;

    // Perfectly center the line on the letters and extend beyond cell boundaries
    final startX = padding + startCol * cellSize + cellSize / 2;
    final startY = padding + startRow * cellSize + cellSize / 2;
    final endX = padding + endCol * cellSize + cellSize / 2;
    final endY = padding + endRow * cellSize + cellSize / 2;
    
    // Extend the line beyond the cell boundaries for better coverage
    final cellCenterOffset = cellSize * 0.6; // Extend 60% of cell size beyond center
    
    // Calculate direction vector for extension
    final deltaX = endX - startX;
    final deltaY = endY - startY;
    final length = (deltaX * deltaX + deltaY * deltaY).sqrt();
    
    // Normalize and extend
    final extendX = length > 0 ? (deltaX / length) * cellCenterOffset : 0;
    final extendY = length > 0 ? (deltaY / length) * cellCenterOffset : 0;
    
    // Extended start and end points
    final extendedStartX = startX - extendX;
    final extendedStartY = startY - extendY;
    final extendedEndX = endX + extendX;
    final extendedEndY = endY + extendY;

    // Draw background line first with extended length
    canvas.drawLine(
      Offset(extendedStartX, extendedStartY),
      Offset(extendedEndX, extendedEndY),
      backgroundPaint,
    );

    // Draw main line on top with extended length
    canvas.drawLine(
      Offset(extendedStartX, extendedStartY),
      Offset(extendedEndX, extendedEndY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}