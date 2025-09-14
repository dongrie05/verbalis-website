import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/history_entry.dart';
import 'package:verbalis/core/models/puzzle.dart';
import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/providers/settings_controller.dart';
import 'package:verbalis/core/repositories/puzzle_repository.dart';
import 'package:verbalis/core/services/share_service.dart';
import 'package:verbalis/core/usecases/check_guess.dart';
import 'package:verbalis/core/utils/diacritics.dart';

final hiveInitProvider = FutureProvider<void>((ref) async {
  await Hive.initFlutter();
  Hive
    ..registerAdapter(PuzzleAdapter())
    ..registerAdapter(GroupAdapter())
    ..registerAdapter(PuzzleProgressAdapter())
    ..registerAdapter(HistoryEntryAdapter());
  await Hive.openBox<Puzzle>(PuzzleRepository.puzzlesBoxName);
  await Hive.openBox<PuzzleProgress>(PuzzleRepository.progressBoxName);
  await Hive.openBox<HistoryEntry>(PuzzleRepository.historyBoxName);
  return;
});

final puzzleRepositoryProvider = Provider<PuzzleRepository>((ref) {
  return PuzzleRepository();
});

final shareServiceProvider = Provider<ShareService>((ref) {
  return SharePlusShareService();
});

class PuzzleController extends StateNotifier<AsyncValue<PuzzleState>> {
  PuzzleController(this._repo, this._ref) : super(const AsyncValue.loading());

  final PuzzleRepository _repo;
  final Ref _ref;

  Future<void> loadDaily(DateTime now) async {
    state = const AsyncValue.loading();
    try {
      final puzzle = await _repo.getDaily(now);
      final existing = _repo.getProgress(puzzle.id);
      final initialState = PuzzleState(
        puzzle: puzzle,
        selected: existing?.selectedWords ?? const [],
        groups: puzzle.groups,
        resolvedGroupIndexes: existing?.groupsResolved ?? const [],
        hintUsed: existing?.hintUsed ?? false,
        errors: existing?.errors ?? 0,
        wordGrid: List<String>.from(puzzle.words)..shuffle(),
      );
      state = AsyncValue.data(initialState);
      if (existing == null) {
        await _repo.saveProgress(PuzzleProgress(
          puzzleId: puzzle.id,
          groupsResolved: const [],
          errors: 0,
          hintUsed: false,
          startTime: DateTime.now(),
          selectedWords: const [],
        ));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadLevel(int level) async {
    state = const AsyncValue.loading();
    try {
      // Generate puzzle for specific level
      final puzzle = await _generateLevelPuzzle(level);
      final existing = _repo.getProgress(puzzle.id);
      final initialState = PuzzleState(
        puzzle: puzzle,
        selected: existing?.selectedWords ?? const [],
        groups: puzzle.groups,
        resolvedGroupIndexes: existing?.groupsResolved ?? const [],
        hintUsed: existing?.hintUsed ?? false,
        errors: existing?.errors ?? 0,
        wordGrid: List<String>.from(puzzle.words)..shuffle(),
      );
      state = AsyncValue.data(initialState);
      if (existing == null) {
        await _repo.saveProgress(PuzzleProgress(
          puzzleId: puzzle.id,
          groupsResolved: const [],
          errors: 0,
          hintUsed: false,
          startTime: DateTime.now(),
          selectedWords: const [],
        ));
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Puzzle> _generateLevelPuzzle(int level) async {
    // Generate puzzle based on level
    final categories = _getCategoriesForLevel(level);
    final words = _generateWordsForCategories(categories);
    
    return Puzzle(
      id: 'level-$level-${DateTime.now().millisecondsSinceEpoch}',
      lang: 'pt-PT',
      difficulty: _getDifficultyForLevel(level),
      seed: level * 1000 + DateTime.now().millisecondsSinceEpoch,
      words: words,
      groups: categories,
      hints: _generateHintsForLevel(level),
      createdAt: DateTime.now().toIso8601String(),
      version: 1,
    );
  }

  List<Group> _getCategoriesForLevel(int level) {
    // Different categories for different levels
    final allCategories = [
      // Level 1-5: Basic categories
      {'label': 'ANIMAIS', 'items': ['GATO', 'CÃO', 'PÁSSARO', 'PEIXE'], 'color': 'orange'},
      {'label': 'CORES', 'items': ['VERMELHO', 'AZUL', 'VERDE', 'AMARELO'], 'color': 'green'},
      {'label': 'FRUTAS', 'items': ['MAÇÃ', 'BANANA', 'LARANJA', 'UVA'], 'color': 'blue'},
      {'label': 'VEÍCULOS', 'items': ['CARRO', 'AUTOCARRO', 'BICICLETA', 'MOTO'], 'color': 'purple'},
      
      // Level 6-10: Intermediate categories
      {'label': 'PROFISSÕES', 'items': ['MÉDICO', 'PROFESSOR', 'POLÍCIA', 'BOMBEIRO'], 'color': 'red'},
      {'label': 'ESPORTES', 'items': ['FUTEBOL', 'BASQUETE', 'TÉNIS', 'NATAÇÃO'], 'color': 'yellow'},
      {'label': 'INSTRUMENTOS', 'items': ['PIANO', 'GUITARRA', 'VIOLINO', 'BATERIA'], 'color': 'pink'},
      {'label': 'PAÍSES', 'items': ['PORTUGAL', 'ESPANHA', 'FRANÇA', 'ITÁLIA'], 'color': 'teal'},
      
      // Level 11+: Advanced categories
      {'label': 'CIÊNCIAS', 'items': ['QUÍMICA', 'FÍSICA', 'BIOLOGIA', 'MATEMÁTICA'], 'color': 'indigo'},
      {'label': 'LITERATURA', 'items': ['ROMANCE', 'POESIA', 'TEATRO', 'ENSAIO'], 'color': 'brown'},
      {'label': 'TECNOLOGIA', 'items': ['COMPUTADOR', 'SMARTPHONE', 'TABLET', 'LAPTOP'], 'color': 'cyan'},
      {'label': 'COZINHA', 'items': ['FACHA', 'COLHER', 'GARFO', 'PRATO'], 'color': 'amber'},
    ];
    
    // Use level as seed for consistent but different categories per level
    final random = Random(level * 1000 + DateTime.now().millisecondsSinceEpoch);
    final shuffledCategories = List<Map<String, dynamic>>.from(allCategories)..shuffle(random);
    
    // Select first 4 categories
    final selectedCategories = <Group>[];
    for (int i = 0; i < 4; i++) {
      final category = shuffledCategories[i];
      selectedCategories.add(Group(
        label: category['label'] as String,
        items: List<String>.from(category['items'] as List),
        color: category['color'] as String,
        isResolved: false,
      ));
    }
    
    return selectedCategories;
  }

  List<String> _generateWordsForCategories(List<Group> categories) {
    final words = <String>[];
    for (final category in categories) {
      words.addAll(category.items);
    }
    words.shuffle(); // Shuffle the words
    return words;
  }

  String _getDifficultyForLevel(int level) {
    if (level <= 5) return 'fácil';
    if (level <= 10) return 'médio';
    if (level <= 15) return 'difícil';
    return 'expert';
  }

  List<String> _generateHintsForLevel(int level) {
    final hints = [
      'Pensa em categorias temáticas',
      'Agrupa palavras relacionadas',
      'Procura por semelhanças',
      'Considera o contexto das palavras',
    ];
    return [hints[level % hints.length]];
  }

  void toggleSelection(String word) {
    final current = state.value;
    if (current == null) return;
    final selected = List<String>.from(current.selected);
    if (selected.contains(word)) {
      selected.remove(word);
    } else {
      if (selected.length >= 4) return;
      selected.add(word);
    }
    state = AsyncValue.data(current.copyWith(selected: selected));
  }

  CheckResult submitSelection() {
    final current = state.value;
    if (current == null) return const CheckResult.wrong();
    final result = checkGuess(current.selected, current);
    if (result.status == CheckStatus.correct && result.correctGroupIndex != null) {
      final idx = result.correctGroupIndex!;
      final updatedGroups = List<Group>.from(current.groups);
      updatedGroups[idx] = Group(
        label: updatedGroups[idx].label,
        items: updatedGroups[idx].items,
        color: updatedGroups[idx].color,
        isResolved: true,
      );
      final resolved = List<int>.from(current.resolvedGroupIndexes)..add(idx);
      final updated = current.copyWith(
        selected: const [],
        groups: updatedGroups,
        resolvedGroupIndexes: resolved,
      );
      state = AsyncValue.data(updated);
      _persistProgress(updated);
      if (resolved.length >= 4) {
        _finishPuzzle(updated);
      }
    } else if (result.status == CheckStatus.wrong) {
      final updated = current.copyWith(errors: current.errors + 1);
      state = AsyncValue.data(updated);
      _persistProgress(updated);
    }
    return result;
  }

  Future<void> shareResult(ShareService share) async {
    final current = state.value;
    if (current == null) return;
    final id = current.puzzle.id;
    final resolved = current.resolvedGroupIndexes.length;
    final msg = 'Verbalis $id — $resolved/4 grupos resolvidos';
    await share.shareText(msg);
  }

  void swapWordsInGrid(int fromIndex, int toIndex) {
    final current = state.value;
    if (current == null) return;
    
    final newGrid = List<String>.from(current.wordGrid);
    if (fromIndex >= 0 && fromIndex < newGrid.length && 
        toIndex >= 0 && toIndex < newGrid.length) {
      final temp = newGrid[fromIndex];
      newGrid[fromIndex] = newGrid[toIndex];
      newGrid[toIndex] = temp;
      
      final updated = current.copyWith(wordGrid: newGrid);
      state = AsyncValue.data(updated);
      _persistProgress(updated);
      
      // Check for completed rows after swap
      _checkForCompletedRows(updated);
    }
  }

  void _checkForCompletedRows(PuzzleState state) {
    final newResolved = List<int>.from(state.resolvedGroupIndexes);
    final updatedGroups = List<Group>.from(state.groups);
    bool hasChanges = false;
    
    print('DEBUG: _checkForCompletedRows called with ${state.resolvedGroupIndexes.length} resolved groups');
    
    // Check each row for 4 words that form a valid group
    for (int row = 0; row < 6; row++) {
      final rowWords = <String>[];
      for (int col = 0; col < 4; col++) {
        final index = row * 4 + col;
        if (index < state.wordGrid.length) {
          rowWords.add(state.wordGrid[index]);
        }
      }
      
      print('DEBUG: Row $row words: $rowWords');
      
      if (rowWords.length == 4) {
        // Check against all unresolved groups to find a match
        for (int groupIndex = 0; groupIndex < state.groups.length; groupIndex++) {
          if (!newResolved.contains(groupIndex)) {
            final group = state.groups[groupIndex];
            // Check if all words in the row match this group (using normalization)
            final groupItems = group.items.map(normalize).toSet();
            final rowWordsSet = rowWords.map(normalize).toSet();
            
            print('DEBUG: Checking row $row against group $groupIndex: ${group.label}');
            print('DEBUG: Group items: ${group.items} -> ${groupItems}');
            print('DEBUG: Row words: $rowWords -> $rowWordsSet');
            print('DEBUG: Match: ${groupItems.length == rowWordsSet.length && groupItems.every((item) => rowWordsSet.contains(item))}');
            
            if (groupItems.length == rowWordsSet.length && 
                groupItems.every((item) => rowWordsSet.contains(item))) {
              // Mark group as resolved
              print('DEBUG: Row $row matches group $groupIndex (${group.label})');
              newResolved.add(groupIndex);
              updatedGroups[groupIndex] = Group(
                label: updatedGroups[groupIndex].label,
                items: updatedGroups[groupIndex].items,
                color: updatedGroups[groupIndex].color,
                isResolved: true,
              );
              hasChanges = true;
              break; // Found a match for this row, move to next row
            }
          }
        }
      }
    }
    
    // Update state if any groups were resolved
    if (hasChanges) {
      final updated = state.copyWith(
        resolvedGroupIndexes: newResolved,
        groups: updatedGroups,
      );
      
      this.state = AsyncValue.data(updated);
      _persistProgress(updated);
      
      print('DEBUG: Resolved groups: ${newResolved.length}/4');
      if (newResolved.length >= 4) {
        print('DEBUG: All 4 groups resolved, calling _finishPuzzle');
        _finishPuzzle(updated);
      }
    } else {
      print('DEBUG: No changes detected in _checkForCompletedRows');
    }
  }

  Future<void> _persistProgress(PuzzleState s) async {
    final existing = _repo.getProgress(s.puzzle.id);
    final progress = PuzzleProgress(
      puzzleId: s.puzzle.id,
      groupsResolved: s.resolvedGroupIndexes,
      errors: s.errors,
      hintUsed: s.hintUsed,
      startTime: existing?.startTime ?? DateTime.now(),
      selectedWords: s.selected,
    );
    await _repo.saveProgress(progress);
  }

  Future<void> _finishPuzzle(PuzzleState s) async {
    print('DEBUG: _finishPuzzle called');
    final existing = _repo.getProgress(s.puzzle.id);
    final start = existing?.startTime ?? DateTime.now();
    final duration = DateTime.now().difference(start).inSeconds;
    
    // Save final progress
    await _persistProgress(s);
    
    // Add to history
    await _repo.addHistory(HistoryEntry(
      puzzleId: s.puzzle.id,
      finishedAt: DateTime.now(),
      durationSec: duration,
      errors: s.errors,
      completed: true,
    ));
    
    // Update current level in settings
    final levelMatch = RegExp(r'level-(\d+)').firstMatch(s.puzzle.id);
    if (levelMatch != null) {
      final currentLevel = int.parse(levelMatch.group(1)!);
      final nextLevel = currentLevel + 1;
      print('DEBUG: Updating level from $currentLevel to $nextLevel');
      _ref.read(settingsProvider.notifier).setCurrentLevel(nextLevel);
    }
    
    // Mark level as completed (for visual feedback)
    final completed = s.copyWith(isCompleted: true);
    state = AsyncValue.data(completed);
    print('DEBUG: Level marked as completed, starting delay for completion screen');
    
    // Show level completion screen after delay
    _showLevelCompletionAfterDelay(s);
  }

  void _showLevelCompletionAfterDelay(PuzzleState s) {
    // Wait 3 seconds before showing completion screen
    print('DEBUG: Starting 3-second delay for level completion screen');
    Future.delayed(const Duration(seconds: 3), () {
      print('DEBUG: 3-second delay completed, showing level completion screen');
      _showLevelCompletion(s);
    });
  }

  void _showLevelCompletion(PuzzleState s) {
    // This will be handled by the UI layer
    // The state will include a flag to show completion screen
    print('DEBUG: Setting showLevelCompletion to true');
    final updated = s.copyWith(showLevelCompletion: true);
    print('DEBUG: Updated state showLevelCompletion: ${updated.showLevelCompletion}');
    state = AsyncValue.data(updated);
    print('DEBUG: State updated, current showLevelCompletion: ${state.value?.showLevelCompletion}');
  }

  void hideLevelCompletion() {
    final current = state.value;
    if (current != null) {
      final updated = current.copyWith(showLevelCompletion: false);
      state = AsyncValue.data(updated);
    }
  }

  Future<void> nextLevel() async {
    final current = state.value;
    if (current != null) {
      // Extract level number from puzzle ID
      final levelMatch = RegExp(r'level-(\d+)').firstMatch(current.puzzle.id);
      if (levelMatch != null) {
        final currentLevel = int.parse(levelMatch.group(1)!);
        final nextLevel = currentLevel + 1;
        await loadLevel(nextLevel);
        // Level is already updated in settings by _finishPuzzle
      }
    }
  }


  Future<void> markHintUsed() async {
    final current = state.value;
    if (current == null || current.hintUsed) return;
    final updated = current.copyWith(hintUsed: true);
    state = AsyncValue.data(updated);
    await _persistProgress(updated);
  }

  void addWordToZone(String word, int zoneIndex) {
    final current = state.value;
    if (current == null) return;
    
    // Remove word from any existing zone
    final newZones = List<List<String>>.from(current.dragZones);
    for (int i = 0; i < newZones.length; i++) {
      newZones[i] = newZones[i].where((w) => w != word).toList();
    }
    
    // Add word to the specified zone if it has space
    if (newZones[zoneIndex].length < 4) {
      newZones[zoneIndex].add(word);
      state = AsyncValue.data(current.copyWith(dragZones: newZones));
      _checkZoneCompletion(zoneIndex, newZones);
    }
  }

  void removeWordFromZone(String word) {
    final current = state.value;
    if (current == null) return;
    
    final newZones = List<List<String>>.from(current.dragZones);
    for (int i = 0; i < newZones.length; i++) {
      if (newZones[i].contains(word)) {
        newZones[i] = newZones[i].where((w) => w != word).toList();
        break;
      }
    }
    state = AsyncValue.data(current.copyWith(dragZones: newZones));
  }

  void _checkZoneCompletion(int zoneIndex, List<List<String>> zones) {
    final current = state.value;
    if (current == null) return;
    
    final zone = zones[zoneIndex];
    if (zone.length == 4) {
      // Check if this forms a valid group
      final result = checkGuess(zone, current);
      if (result.status == CheckStatus.correct && result.correctGroupIndex != null) {
        final groupIndex = result.correctGroupIndex!;
        final newResolved = List<int>.from(current.resolvedGroupIndexes);
        if (!newResolved.contains(groupIndex)) {
          newResolved.add(groupIndex);
          
          // Clear the zone and mark group as resolved
          final updatedZones = List<List<String>>.from(zones);
          updatedZones[zoneIndex] = [];
          
          final updatedGroups = List<Group>.from(current.groups);
          updatedGroups[groupIndex] = Group(
            label: updatedGroups[groupIndex].label,
            items: updatedGroups[groupIndex].items,
            color: updatedGroups[groupIndex].color,
            isResolved: true,
          );
          
          final updated = current.copyWith(
            resolvedGroupIndexes: newResolved,
            dragZones: updatedZones,
            groups: updatedGroups,
          );
          
          state = AsyncValue.data(updated);
          _persistProgress(updated);
          
          if (newResolved.length >= 4) {
            _finishPuzzle(updated);
            // Level increment will be handled by the UI
          }
        }
      } else {
        // Wrong guess - increment errors
        final updated = current.copyWith(
          dragZones: zones,
          errors: current.errors + 1,
        );
        state = AsyncValue.data(updated);
        _persistProgress(updated);
      }
    }
  }
}

final puzzleControllerProvider =
    StateNotifierProvider<PuzzleController, AsyncValue<PuzzleState>>((ref) {
  final repo = ref.watch(puzzleRepositoryProvider);
  return PuzzleController(repo, ref);
});


