import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final t = AppLocalizations.of(context)!;
    final state = ref.watch(wordSearchControllerProvider);
    
    // Debug: Check if state is being watched correctly
    print('DEBUG: Page build - state: ${state.value}');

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
            data: (s) {
              print('DEBUG: WordSearchPage state - isCompleted: ${s.isCompleted}, showLevelCompletion: ${s.showLevelCompletion}');
              print('DEBUG: Page build timestamp: ${DateTime.now().millisecondsSinceEpoch}');
              
              if (s.showLevelCompletion) {
                print('DEBUG: Showing level completion screen');
                return _buildLevelCompletionScreen(context, s);
              } else {
                print('DEBUG: Showing game grid');
                return Column(
                    children: [
                      // Header
                      _buildHeader(context, t, s),
                      
                      // Word list
                      _buildWordList(context, s),
                      
                      // Game grid
                      Expanded(
                        child: s.isCompleted 
                          ? Container(
                              decoration: BoxDecoration(
                                color: colorScheme.surface.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  'Nível Concluído!',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            )
                          : WordSearchGrid(
                              puzzle: s.puzzle,
                              foundWordIndexes: s.foundWordIndexes,
                              selections: s.selections,
                              onCellTap: (row, col) {
                                ref.read(wordSearchControllerProvider.notifier).selectCell(row, col);
                              },
                              onSelectionComplete: () {
                                ref.read(wordSearchControllerProvider.notifier).submitSelection();
                              },
                              onRangeSelected: (sr, sc, er, ec) {
                                // Authoritative validation with full coordinates
                                ref.read(wordSearchControllerProvider.notifier)
                                   .submitWordSelection(sr, sc, er, ec);
                              },
                            ),
                      ),
                      
                    ],
                  );
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations t, dynamic state) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => context.go('/'),
            icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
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
                  'Nível ${state.puzzle.level}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          
          // Hint button
          IconButton(
            onPressed: () {
              ref.read(wordSearchControllerProvider.notifier).useHint();
            },
            icon: Icon(Icons.lightbulb_outline, color: colorScheme.primary),
            tooltip: 'Dica',
          ),
          
          // Menu button
          IconButton(
            onPressed: () => _showPauseMenu(context),
            icon: Icon(Icons.more_vert, color: colorScheme.onSurface),
          ),
        ],
      ),
    );
  }

  Widget _buildWordList(BuildContext context, dynamic state) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
            'Encontre estas palavras:',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.puzzle.words.asMap().entries.map<Widget>((entry) {
              final index = entry.key;
              final word = entry.value;
              final isFound = state.foundWordIndexes.contains(index);
              
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isFound 
                      ? colorScheme.primary.withValues(alpha: 0.2)
                      : colorScheme.surfaceContainerHighest,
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
            }).toList(),
          ),
        ],
      ),
    );
  }


  Widget _buildLevelCompletionScreen(BuildContext context, dynamic state) {
    return WordSearchCompletionDialog(
      currentLevel: state.puzzle.level,
      nextLevel: state.puzzle.level + 1,
    );
  }

  void _showPauseMenu(BuildContext context) {
    final state = ref.read(wordSearchControllerProvider);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Menu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.refresh),
              title: Text('Reiniciar'),
              onTap: () {
                Navigator.pop(context);
                state.whenData((s) {
                  ref.read(wordSearchControllerProvider.notifier).loadLevel(s.puzzle.level);
                });
              },
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('Menu Principal'),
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
