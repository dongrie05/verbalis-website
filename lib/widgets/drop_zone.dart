import 'package:flutter/material.dart';

class DropZone extends StatefulWidget {
  final int index;
  final List<String> words;
  final Color? color;
  final Function(String word, int zoneIndex) onWordDropped;
  final Function(String word) onWordRemoved;

  const DropZone({
    super.key,
    required this.index,
    required this.words,
    required this.onWordDropped,
    required this.onWordRemoved,
    this.color,
  });

  @override
  State<DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<DropZone> {
  bool _isDragOver = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    final isComplete = widget.words.length == 4;
    final zoneColor = widget.color ?? colorScheme.primaryContainer;
    
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) {
        setState(() {
          _isDragOver = true;
        });
        return widget.words.length < 4;
      },
      onAcceptWithDetails: (details) {
        setState(() {
          _isDragOver = false;
        });
        widget.onWordDropped(details.data, widget.index);
      },
      onLeave: (data) {
        setState(() {
          _isDragOver = false;
        });
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: _isDragOver 
                ? zoneColor.withValues(alpha: 0.3)
                : isComplete 
                    ? zoneColor
                    : zoneColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isComplete 
                  ? zoneColor
                  : _isDragOver 
                      ? colorScheme.primary
                      : colorScheme.outline.withValues(alpha: 0.3),
              width: isComplete ? 2 : 1,
            ),
          ),
          child: widget.words.isEmpty
              ? Center(
                  child: Text(
                    'Arraste 4 palavras aqui',
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: widget.words.map((word) => _buildWordChip(word)).toList(),
                      ),
                    ),
                    if (isComplete)
                      Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 20,
                      ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildWordChip(String word) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: () => widget.onWordRemoved(word),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          word,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
