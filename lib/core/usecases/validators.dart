void validateNoOverlap(List<List<String>> groups) {
  final seen = <String>{};
  for (final group in groups) {
    for (final word in group) {
      if (!seen.add(word)) {
        throw ArgumentError('Word "$word" appears in multiple groups');
      }
    }
  }
}

void validateGroupSizes(List<List<String>> groups) {
  for (final group in groups) {
    if (group.length != 4) {
      throw ArgumentError('Each group must have exactly 4 words');
    }
  }
}

void validateWordsUnion(List<List<String>> groups, List<String> words) {
  final union = groups.expand((g) => g).toSet();
  final wordsSet = words.toSet();
  if (union.length != 16) {
    throw ArgumentError('Union must have exactly 16 unique words');
  }
  if (union.difference(wordsSet).isNotEmpty ||
      wordsSet.difference(union).isNotEmpty) {
    throw ArgumentError('Groups union must match words set');
  }
}


