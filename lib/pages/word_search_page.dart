import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:verbalis/core/models/word_search_puzzle.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/core/providers/word_search_controller.dart';
import 'package:verbalis/l10n/app_localizations.dart';
import 'package:verbalis/widgets/word_search_completion_dialog.dart';
import 'package:verbalis/widgets/word_search_grid.dart';

class WordSearchPage extends ConsumerStatefulWidget {
  const WordSearchPage({super.key});

  @override
  ConsumerState<WordSearchPage> createState() => _WordSearchPageState();
}

class _WordSearchPageState extends ConsumerState<WordSearchPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final settings = ref.read(settingsProvider);
      ref.read(wordSearchControllerProvider.notifier).loadLevel(settings.currentWordSearchLevel);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(wordSearchControllerProvider);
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
            data: (s) => s.showLevelCompletion
                ? _buildLevelCompletionScreen(context, s)
                : Column(
                    children: [
                      // Header
                      _buildHeader(context, t, s),
                      
                      // Game content
                      Expanded(
                        child: Row(
                          children: [
                            // Word grid
                            Expanded(
                              flex: 3,
                              child: WordSearchGrid(
                                puzzle: s.puzzle,
                                selectedCells: s.selectedCells,
                                foundWords: s.foundWords,
                                onCellTap: (row, col) {
                                  if (s.isSelecting) {
                                    ref.read(wordSearchControllerProvider.notifier)
                                        .updateSelection(row, col);
                                  } else {
                                    ref.read(wordSearchControllerProvider.notifier)
                                        .startSelection(row, col);
                                  }
                                },
                                onCellLongPress: (row, col) {
                                  ref.read(wordSearchControllerProvider.notifier)
                                      .startSelection(row, col);
                                },
                                onSelectionEnd: () {
                                  ref.read(wordSearchControllerProvider.notifier)
                                      .endSelection();
                                },
                              ),
                            ),
                            
                            // Word list
                            Expanded(
                              flex: 1,
                              child: _buildWordList(context, s),
                            ),
                          ],
                        ),
                      ),
                      
                      // Action buttons
                      _buildActionButtons(context, t, s),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations t, WordSearchState state) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => context.go('/'),
            icon: Icon(
              Icons.arrow_back,
              color: colorScheme.onSurface,
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Title and level
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sopa de Letras',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Nível ${state.puzzle.level} - ${state.puzzle.category}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          
          // Progress indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${state.foundWords.length}/${state.puzzle.words.length}',
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordList(BuildContext context, WordSearchState state) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Palavras a encontrar:',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Expanded(
            child: ListView.builder(
              itemCount: state.puzzle.words.length,
              itemBuilder: (context, index) {
                final word = state.puzzle.words[index];
                final isFound = state.foundWords.any((found) => found.word == word.word);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isFound 
                        ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                        : colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isFound 
                          ? colorScheme.primary
                          : colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    word.word,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isFound 
                          ? colorScheme.primary
                          : colorScheme.onSurface,
                      decoration: isFound ? TextDecoration.lineThrough : null,
                      fontWeight: isFound ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, AppLocalizations t, WordSearchState state) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Clear selection button
          Expanded(
            child: OutlinedButton(
              onPressed: state.isSelecting
                  ? () => ref.read(wordSearchControllerProvider.notifier).clearSelection()
                  : null,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Limpar Seleção',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Menu button
          IconButton(
            onPressed: () => _showMenu(context),
            icon: Icon(
              Icons.more_vert,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCompletionScreen(BuildContext context, WordSearchState state) {
    final levelMatch = RegExp(r'wordsearch-level-(\d+)').firstMatch(state.puzzle.id);
    final currentLevel = levelMatch != null ? int.parse(levelMatch.group(1)!) : 1;
    final nextLevel = currentLevel + 1;
    
    return WordSearchCompletionDialog(
      currentLevel: currentLevel,
      nextLevel: nextLevel,
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Reiniciar Nível'),
              onTap: () {
                Navigator.pop(context);
                final currentState = ref.read(wordSearchControllerProvider).value;
                if (currentState != null) {
                  ref.read(wordSearchControllerProvider.notifier)
                      .loadLevel(currentState.puzzle.level);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Menu Principal'),
              onTap: () {
                Navigator.pop(context);
                context.go('/');
              },
            ),
          ],
        ),
      ),
    );
  }
}
