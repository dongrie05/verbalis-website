import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/providers/puzzle_controller.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/l10n/app_localizations.dart';
import 'package:verbalis/widgets/level_completion_dialog.dart';
import 'package:verbalis/widgets/word_grid.dart';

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
    print('DEBUG: DailyPage build called, state: ${state.runtimeType}');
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
            data: (s) {
              print('DEBUG: UI - showLevelCompletion: ${s.showLevelCompletion}');
              return s.showLevelCompletion
                  ? _buildLevelCompletionScreen(context, s)
                  : Column(
                    children: [
                      // Header com progresso, dicas e menu
                      _buildHeader(context, t, s),
                      
                      // Word grid for drag and drop
                      Expanded(
                        child: WordGrid(
                          words: s.wordGrid,
                          resolvedGroupIndexes: s.resolvedGroupIndexes,
                          groups: s.groups,
                          isCompleted: s.isCompleted,
                        ),
                      ),
                      
                      // Ad banner space
                      _buildAdBanner(context),
                    ],
                  );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations t, PuzzleState state) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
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
              '${t.level} ${_extractLevelFromId(state.puzzle.id)}',
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          
          const Spacer(),
          
          // Hint button
          IconButton(
            onPressed: state.puzzle.hints.isNotEmpty ? () {
              final hint = state.puzzle.hints.first;
              ref.read(puzzleControllerProvider.notifier).markHintUsed();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${t.hint}: $hint')),
              );
            } : null,
            icon: Icon(
              Icons.lightbulb_outline,
              color: colorScheme.onSurface,
            ),
            style: IconButton.styleFrom(
              backgroundColor: colorScheme.surface.withValues(alpha: 0.8),
              shape: const CircleBorder(),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Menu button
          IconButton(
            onPressed: () => _showPauseMenu(context),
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





  void _showPauseMenu(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => _buildPauseMenu(context),
    );
  }

  Widget _buildPauseMenu(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 320,
        decoration: BoxDecoration(
          color: Colors.amber[50],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with orange banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Pause',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.teal,
                      shape: const CircleBorder(),
                    ),
                  ),
                ],
              ),
            ),
            
            // Settings controls
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Music control
                  Row(
                    children: [
                      Icon(Icons.music_note, color: colorScheme.primary),
                      const SizedBox(width: 12),
                      Text('Music'),
                      const Spacer(),
                      SizedBox(
                        width: 100,
                        child: Slider(
                          value: settings.musicVolume,
                          onChanged: (value) => settingsNotifier.setMusicVolume(value),
                          activeColor: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Sound control
                  Row(
                    children: [
                      Icon(Icons.volume_up, color: colorScheme.primary),
                      const SizedBox(width: 12),
                      Text('Sound'),
                      const Spacer(),
                      SizedBox(
                        width: 100,
                        child: Slider(
                          value: settings.soundVolume,
                          onChanged: (value) => settingsNotifier.setSoundVolume(value),
                          activeColor: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            // Restart level logic here
                            ref.read(puzzleControllerProvider.notifier).loadLevel(settings.currentLevel);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text('RESTART'),
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            context.go('/');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text('MAIN MENU'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdBanner(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Container(
      width: double.infinity,
      height: 60,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Center(
        child: Text(
          'Ad Banner Space',
          style: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.6),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCompletionScreen(BuildContext context, PuzzleState state) {
    // Extract current level from puzzle ID
    final levelMatch = RegExp(r'level-(\d+)').firstMatch(state.puzzle.id);
    final currentLevel = levelMatch != null ? int.parse(levelMatch.group(1)!) : 1;
    final nextLevel = currentLevel + 1;
    
    return LevelCompletionDialog(
      currentLevel: currentLevel,
      nextLevel: nextLevel,
    );
  }

  int _extractLevelFromId(String puzzleId) {
    final levelMatch = RegExp(r'level-(\d+)').firstMatch(puzzleId);
    if (levelMatch != null) {
      return int.parse(levelMatch.group(1)!);
    }
    return 1; // Default level if not found
  }
}


