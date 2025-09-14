import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/providers/puzzle_controller.dart';

class WordGrid extends ConsumerWidget {
  final List<String> words;
  final List<int> resolvedGroupIndexes;
  final List<Group> groups;
  final bool isCompleted;

  const WordGrid({
    super.key,
    required this.words,
    required this.resolvedGroupIndexes,
    required this.groups,
    this.isCompleted = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCompleted 
            ? colorScheme.primaryContainer.withValues(alpha: 0.3)
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted 
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.3),
          width: isCompleted ? 2 : 1,
        ),
        boxShadow: isCompleted ? [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ] : null,
      ),
      child: Column(
        children: [
          // Level completed message or instructions
          if (isCompleted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              margin: const EdgeInsets.only(bottom: 8),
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
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Nível Completado!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'Arraste as palavras para organizar em linhas de 4',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 16),
          
          // Grid of words (6 rows x 4 columns) with category labels
          Expanded(
            child: Column(
              children: List.generate(6, (row) {
                final isResolvedRow = _isRowResolved(row);
                final resolvedGroup = isResolvedRow ? _getResolvedGroupForRow(row) : null;
                
                return Column(
                  children: [
                    // Category label for resolved rows
                    if (isResolvedRow && resolvedGroup != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          resolvedGroup.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: _getGroupColor(resolvedGroup.color),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    
                    // Row of words
                    Row(
                      children: List.generate(4, (col) {
                        final index = row * 4 + col;
                        if (index >= words.length) {
                          return const SizedBox.shrink();
                        }
                        
                        final word = words[index];
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            height: 65, // Reduced height for smaller container
                            child: _buildWordTile(
                              context,
                              word,
                              index,
                              resolvedGroup,
                              ref,
                            ),
                          ),
                        );
                      }),
                    ),
                    
                    // Spacing between rows
                    if (row < 5) const SizedBox(height: 8),
                  ],
                );
              }),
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
    
    // Check if this word is in a resolved group
    final isInResolvedGroup = resolvedGroup != null;
    
    // Regular draggable word tile
    return Draggable<int>(
      data: index,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 140,
            height: 50,
          decoration: BoxDecoration(
            color: isInResolvedGroup 
                ? _getGroupColor(resolvedGroup?.color ?? '')
                : colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isInResolvedGroup 
                  ? _getGroupColor(resolvedGroup?.color ?? '').withValues(alpha: 0.8)
                  : colorScheme.primary.withValues(alpha: 0.8),
              width: 2,
            ),
          ),
          child: Center(
          child: Text(
            word,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13, // Smaller font size for drag feedback
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              word,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w500,
                fontSize: 11, // Smaller font size for dragging state
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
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
          final isHovered = candidateData.isNotEmpty;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isInResolvedGroup
                  ? _getGroupColor(resolvedGroup?.color ?? '')
                  : isHovered 
                      ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                      : colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isInResolvedGroup
                    ? _getGroupColor(resolvedGroup?.color ?? '').withValues(alpha: 0.8)
                    : isHovered 
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.3),
                width: isHovered || isInResolvedGroup ? 2 : 1,
              ),
            ),
            child: Center(
            child: Text(
              word,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isInResolvedGroup 
                    ? Colors.white
                    : colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 11, // Smaller font size for better fit
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            ),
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
