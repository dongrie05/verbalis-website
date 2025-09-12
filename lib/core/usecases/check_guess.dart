import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/utils/diacritics.dart';

enum CheckStatus { correct, nearMiss, wrong }

class CheckResult {
  final CheckStatus status;
  final int? correctGroupIndex;
  final int nearMissMatches;

  const CheckResult.correct(this.correctGroupIndex)
      : status = CheckStatus.correct,
        nearMissMatches = 4;

  const CheckResult.nearMiss(this.nearMissMatches)
      : status = CheckStatus.nearMiss,
        correctGroupIndex = null;

  const CheckResult.wrong()
      : status = CheckStatus.wrong,
        correctGroupIndex = null,
        nearMissMatches = 0;
}

CheckResult checkGuess(List<String> selected, PuzzleState state) {
  if (selected.length != 4) {
    return const CheckResult.wrong();
  }
  final normSelected = selected.map(normalize).toSet();
  int bestNearMiss = 0;

  for (var i = 0; i < state.groups.length; i++) {
    final group = state.groups[i];
    final groupSet = group.items.map(normalize).toSet();
    final intersection = normSelected.intersection(groupSet);
    if (intersection.length == 4) {
      return CheckResult.correct(i);
    }
    if (intersection.length > bestNearMiss) {
      bestNearMiss = intersection.length;
    }
  }

  if (bestNearMiss == 3) {
    return const CheckResult.nearMiss(3);
  }
  return const CheckResult.wrong();
}


