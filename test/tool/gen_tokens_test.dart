import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/gen_tokens.dart';

Map<String, dynamic> _fixture({String light = '#112233'}) => {
  'color': {
    'tokens': [
      {
        'name': 'on-ink',
        'value': {'light': light, 'dark': 'rgba(0,0,0,0.5)'},
      },
      {
        'name': 'chart-1',
        'value': {'light': '{on-ink}', 'dark': '{on-ink}'},
      },
    ],
  },
  'type': {
    'groups': [
      {
        'styles': [
          {
            'name': 'amount-lg',
            'fontSize': '34px',
            'lineHeight': '40px',
            'fontWeight': 700,
            'letterSpacing': '-1px',
          },
        ],
      },
    ],
  },
  'spacing': {
    'tokens': [
      {'name': 'space-4', 'value': '16px'},
    ],
  },
  'radius': {
    'tokens': [
      {'name': 'radius-pill', 'value': '999px'},
    ],
  },
  'size': {
    'tokens': [
      {'name': 'size-tap', 'value': '44px'},
    ],
  },
  'shadow': {
    'tokens': [
      {
        'name': 'shadow-glass',
        'value': {
          'light': '0 8px 32px rgba(0,0,0,0.12)',
          'dark': '0 8px 32px rgba(0,0,0,0.6)',
        },
      },
    ],
  },
};

void main() {
  test('fixture maps to the expected classes', () {
    final out = generate(_fixture());
    expect(out, contains('static const onInk = CupertinoDynamicColor'));
    expect(out, contains('color: Color(0xFF112233)'));
    // rgba(0,0,0,0.5) -> alpha 0.5 * 255 = 127.5 -> 128 -> 0x80
    expect(out, contains('darkColor: Color(0x80000000)'));
    // {on-ink} reference resolves to the same literal.
    expect(RegExp(r'Color\(0xFF112233\)').allMatches(out).length, 2);
    expect(out, contains('static const chart1 ='));
    expect(out, contains('static const amountLg = TextStyle('));
    expect(out, contains('height: 1.1764705882352942'));
    expect(out, contains('letterSpacing: -1'));
    expect(out, contains('FontFeature.tabularFigures()'));
    expect(out, contains('static const double s4 = 16;'));
    expect(out, contains('static const double pill = 999;'));
    expect(out, contains('static const double tap = 44;'));
    expect(out, contains('static const glass = KShadow('));
    expect(out, contains('Color(0x1F000000)'));
  });

  test('unknown colour format throws', () {
    expect(
      () => generate(_fixture(light: 'hsl(0,0%,0%)')),
      throwsFormatException,
    );
  });

  test('rgba alpha outside 0..1 throws', () {
    for (final bad in [
      'rgba(0,0,0,1.5)',
      'rgba(0,0,0,2)',
      'rgba(0,0,0,1.2.3)',
    ]) {
      expect(() => generate(_fixture(light: bad)), throwsFormatException);
    }
    expect(generate(_fixture(light: 'rgba(0,0,0,1)')), contains('0xFF000000'));
  });

  test('committed tokens.g.dart is what the generator produces', () {
    final json = jsonDecode(
      File('design/tokens.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(
      File('lib/core/design/tokens.g.dart').readAsStringSync(),
      generate(json),
    );
  });

  test('run exits non-zero on a bad token file and zero on a good one', () {
    final dir = Directory.systemTemp.createTempSync('gen_tokens_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final out = '${dir.path}/out.dart';

    File('${dir.path}/bad.json')
        .writeAsStringSync(jsonEncode(_fixture(light: 'blue')));
    expect(run(['${dir.path}/bad.json', out]), isNonZero);
    expect(File(out).existsSync(), isFalse);

    File('${dir.path}/good.json').writeAsStringSync(jsonEncode(_fixture()));
    expect(run(['${dir.path}/good.json', out]), 0);
    expect(File(out).readAsStringSync(), generate(_fixture()));
  });
}
