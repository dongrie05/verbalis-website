import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/history_entry.dart';
import 'package:verbalis/core/models/puzzle.dart';
import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/repositories/puzzle_repository.dart';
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

class PuzzleController extends StateNotifier<AsyncValue<PuzzleState>> {
  PuzzleController(this._repo) : super(const AsyncValue.loading());

  final PuzzleRepository _repo;

  Future<void> loadDaily(DateTime now) async {
    state = const AsyncValue.loading();
    try {
      final puzzle = await _repo.getDaily(now);
      state = AsyncValue.data(PuzzleState(
        puzzle: puzzle,
        selected: const [],
        groups: puzzle.groups,
        resolvedGroupIndexes: const [],
        hintUsed: false,
        errors: 0,
      ));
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
      state = AsyncValue.data(current.copyWith(
        selected: const [],
        groups: updatedGroups,
        resolvedGroupIndexes: resolved,
      ));
    } else if (result.status == CheckStatus.wrong) {
      state = AsyncValue.data(current.copyWith(errors: current.errors + 1));
    }
    return result;
  }
}

final puzzleControllerProvider =
    StateNotifierProvider<PuzzleController, AsyncValue<PuzzleState>>((ref) {
  final repo = ref.watch(puzzleRepositoryProvider);
  return PuzzleController(repo);
});


