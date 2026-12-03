import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _hex = RegExp(r'Color(\.from\w*)?\(\s*(0x|\d|alpha:)|#[0-9A-Fa-f]{6}\b');

/// Lines under [root] that hold a colour literal, except in tokens.g.dart.
List<String> _offenders(Directory root) => [
  for (final f in root.listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.dart') && !f.path.endsWith('tokens.g.dart'))
      for (final (i, line) in f.readAsLinesSync().indexed)
        if (_hex.hasMatch(line)) '${f.path}:${i + 1}: ${line.trim()}',
];

void main() {
  test('no hex colour literal under lib/ outside tokens.g.dart', () {
    expect(_offenders(Directory('lib')), isEmpty);
  });

  test('the guard catches a planted literal and ignores tokens.g.dart', () {
    final dir = Directory.systemTemp.createTempSync('hex_guard');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/tokens.g.dart')
        .writeAsStringSync('const a = Color(0xFF000000);');
    expect(_offenders(dir), isEmpty);

    File('${dir.path}/widget.dart')
        .writeAsStringSync('final c = Color(0xFF112233);');
    File('${dir.path}/other.dart').writeAsStringSync("const s = '#8B1E3F';");
    expect(_offenders(dir), hasLength(2));

    // One planted literal per form the regex must catch.
    const forms = [
      'final c = Color(0xFF112233);',
      'final c = Color( 0xFF112233);',
      'final c = Color(4279312947);',
      'final c = Color.fromARGB(255, 1, 2, 3);',
      'final c = Color.fromRGBO(1, 2, 3, 1);',
      'final c = Color.from(alpha: 1, red: 0, green: 0, blue: 0);',
      "const s = '#8B1E3F';",
    ];
    for (final (i, form) in forms.indexed) {
      final d = Directory('${dir.path}/form$i')..createSync();
      File('${d.path}/a.dart').writeAsStringSync(form);
      expect(_offenders(d), hasLength(1), reason: form);
    }
    final ok = Directory('${dir.path}/ok')..createSync();
    File('${ok.path}/a.dart').writeAsStringSync(
      'final c = Color(someValue); final d = Foo.resolve(x, y);',
    );
    expect(_offenders(ok), isEmpty);
  });
}
