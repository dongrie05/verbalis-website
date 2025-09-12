import 'package:hive/hive.dart';
import 'package:verbalis/core/models/history_entry.dart';
import 'package:verbalis/core/models/puzzle.dart';
import 'package:verbalis/core/usecases/fetch_daily_puzzle.dart';

class PuzzleRepository {
  static const String puzzlesBoxName = 'puzzles';
  static const String progressBoxName = 'progress';
  static const String historyBoxName = 'history';

  Box<Puzzle> get _puzzlesBox => Hive.box<Puzzle>(puzzlesBoxName);
  Box<PuzzleProgress> get _progressBox => Hive.box<PuzzleProgress>(progressBoxName);
  Box<HistoryEntry> get _historyBox => Hive.box<HistoryEntry>(historyBoxName);

  Future<Puzzle> getDaily(DateTime localDate) async {
    final y = localDate.year.toString().padLeft(4, '0');
    final m = localDate.month.toString().padLeft(2, '0');
    final d = localDate.day.toString().padLeft(2, '0');
    final id = '$y-$m-$d-ptPT-001';
    final cached = _puzzlesBox.get(id);
    if (cached != null) return cached;
    final puzzle = await fetchDailyPuzzle(localDate);
    await _puzzlesBox.put(puzzle.id, puzzle);
    return puzzle;
  }

  PuzzleProgress? getProgress(String puzzleId) => _progressBox.get(puzzleId);

  Future<void> saveProgress(PuzzleProgress progress) async {
    await _progressBox.put(progress.puzzleId, progress);
  }

  Future<void> addHistory(HistoryEntry entry) async {
    await _historyBox.put(entry.puzzleId, entry);
  }

  Iterable<HistoryEntry> getHistory() => _historyBox.values;
}


