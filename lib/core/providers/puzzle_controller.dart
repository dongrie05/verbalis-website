import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/history_entry.dart';
import 'package:verbalis/core/models/puzzle.dart';
import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/repositories/puzzle_repository.dart';
import 'package:verbalis/core/services/share_service.dart';
import 'package:verbalis/core/usecases/check_guess.dart';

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
  PuzzleController(this._repo) : super(const AsyncValue.loading());

  final PuzzleRepository _repo;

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
    final existing = _repo.getProgress(s.puzzle.id);
    final start = existing?.startTime ?? DateTime.now();
    final duration = DateTime.now().difference(start).inSeconds;
    await _repo.addHistory(HistoryEntry(
      puzzleId: s.puzzle.id,
      finishedAt: DateTime.now(),
      durationSec: duration,
      errors: s.errors,
      completed: true,
    ));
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
  return PuzzleController(repo);
});


