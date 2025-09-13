import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/providers/puzzle_controller.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/l10n/app_localizations.dart';
import 'package:verbalis/widgets/category_group.dart';
import 'package:verbalis/widgets/drop_zone.dart';
import 'package:verbalis/widgets/word_tile.dart';

class DailyPage extends ConsumerStatefulWidget {
  const DailyPage({super.key});

  @override
  ConsumerState<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends ConsumerState<DailyPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final settings = ref.read(settingsProvider);
      ref.read(puzzleControllerProvider.notifier).loadLevel(settings.currentLevel);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(puzzleControllerProvider);
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primaryContainer.withValues(alpha: 0.3),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: state.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Erro: $e')),
            data: (s) => Column(
              children: [
                // Header com progresso e menu
                _buildHeader(context, t, s),
                
                // Instruções
                _buildInstructions(context, t),
                
                        // Categorias resolvidas
                        if (s.resolvedGroups.isNotEmpty) ...[
                          _buildResolvedGroups(context, s),
                        ],
                        
                        // Zonas de drop
                        _buildDropZones(context, s, t),
                        
                        // Grid de palavras
                        Expanded(
                          child: _buildWordGrid(context, s, t),
                        ),
                        
                        // Botões de ação
                        _buildActionButtons(context, s, t),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations t, PuzzleState state) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Progress indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.layers,
                  size: 16,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${state.resolvedGroups.length}/4',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          
          const Spacer(),
          
          // Level indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${t.level} ${settings.currentLevel}',
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          
          const Spacer(),
          
          // Menu button
          IconButton(
            onPressed: () => context.go('/'),
            icon: Icon(
              Icons.more_horiz,
              color: colorScheme.onSurface,
            ),
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.surface.withValues(alpha: 0.8),
              shape: const CircleBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions(BuildContext context, AppLocalizations t) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        'Arraste as palavras para as linhas abaixo. Quando 4 palavras da mesma categoria estiverem alinhadas, elas serão bloqueadas automaticamente.',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildResolvedGroups(BuildContext context, PuzzleState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: state.resolvedGroups.map((group) => CategoryGroup(
          categoryName: group.label,
          words: group.items,
          color: _getGroupColor(group.color),
        )).toList(),
      ),
    );
  }

  Widget _buildDropZones(BuildContext context, PuzzleState state, AppLocalizations t) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Arraste 4 palavras para cada linha',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ...List.generate(4, (index) => DropZone(
            index: index,
            words: state.dragZones[index],
            onWordDropped: (word, zoneIndex) {
              ref.read(puzzleControllerProvider.notifier).addWordToZone(word, zoneIndex);
              // Check if puzzle is complete after dropping word
              _checkPuzzleCompletion();
            },
            onWordRemoved: (word) {
              ref.read(puzzleControllerProvider.notifier).removeWordFromZone(word);
            },
            color: _getZoneColor(index),
          )),
        ],
      ),
    );
  }

  Widget _buildWordGrid(BuildContext context, PuzzleState state, AppLocalizations t) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Filtrar palavras que não estão em grupos resolvidos nem nas zonas de drop
    final resolvedWords = state.resolvedGroups.expand((group) => group.items).toSet();
    final droppedWords = state.dragZones.expand((zone) => zone).toSet();
    final availableWords = state.puzzle.words.where((word) => 
      !resolvedWords.contains(word) && !droppedWords.contains(word)
    ).toList();
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 2.5,
        ),
        itemCount: availableWords.length,
        itemBuilder: (context, index) {
          final word = availableWords[index];
          
          return WordTile(
                    word: word,
                    selected: false,
                    onTap: () {},
                    isDraggable: true,
                    onDragStarted: () {
                      // Opcional: adicionar feedback visual
                    },
                    onDragEnd: () {
                      // Opcional: adicionar feedback visual
                    },
                  );
        },
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, PuzzleState state, AppLocalizations t) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Hint button
          Expanded(
            child: OutlinedButton.icon(
              onPressed: state.puzzle.hints.isNotEmpty ? () {
                final hint = state.puzzle.hints.first;
                ref.read(puzzleControllerProvider.notifier).markHintUsed();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${t.hint}: $hint')),
                );
              } : null,
              icon: const Icon(Icons.lightbulb_outline),
              label: Text(t.hint),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Share button
          IconButton(
            onPressed: () async {
              final share = ref.read(shareServiceProvider);
              await ref.read(puzzleControllerProvider.notifier).shareResult(share);
            },
            icon: const Icon(Icons.share),
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.surface,
              foregroundColor: colorScheme.onSurface,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getZoneColor(int index) {
    switch (index) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.green;
      case 2:
        return Colors.blue;
      case 3:
        return Colors.purple;
      default:
        return Colors.grey;
    }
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
      default:
        return Colors.grey;
    }
  }

  void _checkPuzzleCompletion() {
    final state = ref.read(puzzleControllerProvider);
    if (state.value != null && state.value!.resolvedGroups.length >= 4) {
      _incrementLevel();
    }
  }

  void _incrementLevel() {
    // Increment level in settings
    ref.read(settingsProvider.notifier).incrementLevel();
    
    // Show completion message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Parabéns! Nível completado!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
    
    // Load next level after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      final settings = ref.read(settingsProvider);
      ref.read(puzzleControllerProvider.notifier).loadLevel(settings.currentLevel);
    });
  }
}


