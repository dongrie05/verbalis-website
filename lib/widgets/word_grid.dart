import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/providers/puzzle_controller.dart';
import 'package:verbalis/widgets/word_tile.dart';

class WordGrid extends ConsumerWidget {
  final List<String> words;
  final List<int> resolvedGroupIndexes;
  final List<Group> groups;

  const WordGrid({
    super.key,
    required this.words,
    required this.resolvedGroupIndexes,
    required this.groups,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          // Instructions
          Text(
            'Arraste as palavras para organizar em linhas de 4',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          
          // Grid of words (6 rows x 4 columns)
          Expanded(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.5,
              ),
              itemCount: 24, // 6 rows x 4 columns
              itemBuilder: (context, index) {
                if (index >= words.length) {
                  return const SizedBox.shrink();
                }
                
                final word = words[index];
                final row = index ~/ 4;
                final isResolvedRow = _isRowResolved(row);
                final resolvedGroup = isResolvedRow ? _getResolvedGroupForRow(row) : null;
                
                return _buildWordTile(
                  context,
                  word,
                  index,
                  resolvedGroup,
                  ref,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordTile(
    BuildContext context,
    String word,
    int index,
    Group? resolvedGroup,
    WidgetRef ref,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    if (resolvedGroup != null) {
      // This row is resolved, show with category color and label
      return Container(
        decoration: BoxDecoration(
          color: _getGroupColor(resolvedGroup.color),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _getGroupColor(resolvedGroup.color).withValues(alpha: 0.8),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              resolvedGroup.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              word,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    
    // Regular draggable word tile
    return Draggable<int>(
      data: index,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 80,
          height: 40,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              word,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.5,
        child: WordTile(
          word: word,
          selected: false,
          onTap: () {},
          isGrouped: false,
          isDraggable: false,
        ),
      ),
      child: DragTarget<int>(
        onWillAcceptWithDetails: (details) => true,
        onAcceptWithDetails: (details) {
          if (details.data != index) {
            ref.read(puzzleControllerProvider.notifier).swapWordsInGrid(
              details.data,
              index,
            );
          }
        },
        builder: (context, candidateData, rejectedData) {
          return WordTile(
            word: word,
            selected: false,
            onTap: () {},
            isGrouped: false,
            isDraggable: true,
          );
        },
      ),
    );
  }

  bool _isRowResolved(int row) {
    if (row >= 6) return false;
    
    final startIndex = row * 4;
    final endIndex = startIndex + 4;
    
    if (endIndex > words.length) return false;
    
    final rowWords = words.sublist(startIndex, endIndex);
    
    // Check if this row forms a valid group
    for (final group in groups) {
      if (resolvedGroupIndexes.contains(groups.indexOf(group))) {
        final groupWords = group.items.toSet();
        final rowWordsSet = rowWords.toSet();
        
        if (groupWords.length == rowWordsSet.length && 
            groupWords.containsAll(rowWordsSet)) {
          return true;
        }
      }
    }
    
    return false;
  }

  Group? _getResolvedGroupForRow(int row) {
    if (row >= 6) return null;
    
    final startIndex = row * 4;
    final endIndex = startIndex + 4;
    
    if (endIndex > words.length) return null;
    
    final rowWords = words.sublist(startIndex, endIndex);
    
    // Find the resolved group that matches this row
    for (final group in groups) {
      if (resolvedGroupIndexes.contains(groups.indexOf(group))) {
        final groupWords = group.items.toSet();
        final rowWordsSet = rowWords.toSet();
        
        if (groupWords.length == rowWordsSet.length && 
            groupWords.containsAll(rowWordsSet)) {
          return group;
        }
      }
    }
    
    return null;
  }

  Color _getGroupColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'orange':
        return Colors.orange;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'red':
        return Colors.red;
      case 'yellow':
        return Colors.yellow;
      case 'pink':
        return Colors.pink;
      case 'teal':
        return Colors.teal;
      case 'indigo':
        return Colors.indigo;
      case 'brown':
        return Colors.brown;
      case 'cyan':
        return Colors.cyan;
      case 'amber':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }
}
