import 'package:flutter_test/flutter_test.dart';
import 'package:verbalis/core/usecases/validators.dart';

void main() {
  test('validateGroupSizes passes for 4 each', () {
    validateGroupSizes([
      ['a', 'b', 'c', 'd'],
      ['e', 'f', 'g', 'h'],
      ['i', 'j', 'k', 'l'],
      ['m', 'n', 'o', 'p'],
    ]);
  });

  test('validateGroupSizes throws when not 4', () {
    expect(
      () => validateGroupSizes([
        ['a', 'b', 'c'],
        ['e', 'f', 'g', 'h'],
        ['i', 'j', 'k', 'l'],
        ['m', 'n', 'o', 'p'],
      ]),
      throwsArgumentError,
    );
  });

  test('validateNoOverlap throws on duplicates', () {
    expect(
      () => validateNoOverlap([
        ['a', 'b', 'c', 'd'],
        ['d', 'f', 'g', 'h'],
        ['i', 'j', 'k', 'l'],
        ['m', 'n', 'o', 'p'],
      ]),
      throwsArgumentError,
    );
  });

  test('validateWordsUnion throws when mismatch with words', () {
    expect(
      () => validateWordsUnion([
        ['a', 'b', 'c', 'd'],
        ['e', 'f', 'g', 'h'],
        ['i', 'j', 'k', 'l'],
        ['m', 'n', 'o', 'p'],
      ],
          // order mismatch OK but missing word will throw
          ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'x']),
      throwsArgumentError,
    );
  });
}


