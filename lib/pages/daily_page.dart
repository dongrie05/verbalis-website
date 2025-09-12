import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/providers/puzzle_controller.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/core/usecases/check_guess.dart';
import 'package:verbalis/l10n/app_localizations.dart';
import 'package:verbalis/widgets/category_group.dart';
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
      ref.read(puzzleControllerProvider.notifier).loadDaily(DateTime.now());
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
        t.groupFourWords,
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

  Widget _buildWordGrid(BuildContext context, PuzzleState state, AppLocalizations t) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    // Filtrar palavras que não estão em grupos resolvidos
    final resolvedWords = state.resolvedGroups.expand((group) => group.items).toSet();
    final availableWords = state.puzzle.words.where((word) => !resolvedWords.contains(word)).toList();
    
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
          final isSelected = state.selected.contains(word);
          
          return WordTile(
            word: word,
            selected: isSelected,
            onTap: () {
              ref.read(puzzleControllerProvider.notifier).toggleSelection(word);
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
          // Submit button
          Expanded(
            child: FilledButton.icon(
              onPressed: state.selected.length == 4 ? () {
                final result = ref.read(puzzleControllerProvider.notifier).submitSelection();
                _handleSubmitResult(context, result, t);
              } : null,
              icon: const Icon(Icons.check),
              label: Text(t.submit),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Hint button
          OutlinedButton.icon(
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
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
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

  void _handleSubmitResult(BuildContext context, CheckResult result, AppLocalizations t) {
    switch (result.status) {
      case CheckStatus.correct:
        // Incrementar nível quando correto
        ref.read(settingsProvider.notifier).incrementLevel();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.correct),
            backgroundColor: Colors.green,
          ),
        );
        break;
      case CheckStatus.nearMiss:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.nearMiss),
            backgroundColor: Colors.orange,
          ),
        );
        break;
      case CheckStatus.wrong:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.incorrect),
            backgroundColor: Colors.red,
          ),
        );
        break;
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
}


