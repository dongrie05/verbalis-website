import 'package:flutter_test/flutter_test.dart';
import 'package:verbalis/core/utils/diacritics.dart';

void main() {
  test('normalize removes diacritics and lowercases', () {
    expect(normalize('ÁÉÍÓÚÇãõÂÊÎÔÛ'), 'aeioucaoaeiou');
    expect(normalize('MaÇã'), 'maca');
  });
}


