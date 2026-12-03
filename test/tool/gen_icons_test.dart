import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/gen_icons.dart';

void main() {
  test('committed k_icons.g.dart is what the generator produces', () {
    final names = File('tool/icons.txt')
        .readAsLinesSync()
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    expect(
      File('lib/core/design/k_icons.g.dart').readAsStringSync(),
      generate(names),
    );
  });

  test('generates one enum value per name', () {
    final out = generate(['arrow-path', 'ellipsis-horizontal-circle']);
    expect(out, contains("arrowPath('arrow-path')"));
    expect(
      out,
      contains("ellipsisHorizontalCircle('ellipsis-horizontal-circle');"),
    );
  });

  test('rejects bad, duplicate and fallback-less lists', () {
    expect(() => generate(['Bad_Name']), throwsFormatException);
    expect(
      () => generate(['a', 'a', 'ellipsis-horizontal-circle']),
      throwsFormatException,
    );
    expect(() => generate(['home']), throwsFormatException);
    expect(() => generate([]), throwsFormatException);
  });
}
