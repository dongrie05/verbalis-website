import 'package:flutter/material.dart';

class WordTile extends StatelessWidget {
  final String word;
  final bool selected;
  final VoidCallback onTap;
  final bool isGrouped;
  final Color? groupColor;

  const WordTile({
    super.key, 
    required this.word, 
    required this.selected, 
    required this.onTap,
    this.isGrouped = false,
    this.groupColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    Color tileColor;
    Color borderColor;
    Color textColor;
    
    if (isGrouped && groupColor != null) {
      tileColor = groupColor!;
      borderColor = groupColor!;
      textColor = Colors.white;
    } else if (selected) {
      tileColor = colorScheme.primaryContainer;
      borderColor = colorScheme.primary;
      textColor = colorScheme.onPrimaryContainer;
    } else {
      tileColor = colorScheme.surface;
      borderColor = colorScheme.outline.withValues(alpha: 0.3);
      textColor = colorScheme.onSurface;
    }

    return Semantics(
      button: true,
      label: 'Palavra: $word',
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: selected || isGrouped ? 2 : 1,
            ),
            boxShadow: selected ? [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ] : null,
          ),
          child: Text(
            word,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected || isGrouped ? FontWeight.w600 : FontWeight.w500,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}


