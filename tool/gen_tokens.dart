// Generates lib/core/design/tokens.g.dart from design/tokens.json.
//
//   fvm dart run tool/gen_tokens.dart [input.json] [output.dart]
import 'dart:convert';
import 'dart:io';

import 'package:dart_style/dart_style.dart';

const _defaultIn = 'design/tokens.json';
const _defaultOut = 'lib/core/design/tokens.g.dart';

/// Runs the generator. Returns the process exit code.
int run(List<String> args) {
  final input = args.isNotEmpty ? args[0] : _defaultIn;
  final output = args.length > 1 ? args[1] : _defaultOut;
  try {
    final json =
        jsonDecode(File(input).readAsStringSync()) as Map<String, dynamic>;
    File(output).writeAsStringSync(generate(json));
    return 0;
  } on Object catch (e) {
    stderr.writeln('gen_tokens failed: $e');
    return 1;
  }
}

void main(List<String> args) => exitCode = run(args);

/// Builds the formatted Dart source for [tokens].
String generate(Map<String, dynamic> tokens) {
  final buf = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln(
      '// Source: design/tokens.json. Run: fvm dart run tool/gen_tokens.dart',
    )
    ..writeln("import 'package:cupertino_ui/cupertino_ui.dart';")
    ..writeln()
    ..write(_colors(tokens['color'] as Map<String, dynamic>))
    ..write(_text(tokens['type'] as Map<String, dynamic>))
    ..write(_doubles('KSpace', tokens['spacing'], 'space-', 's'))
    ..write(_doubles('KRadius', tokens['radius'], 'radius-', ''))
    ..write(_doubles('KSize', tokens['size'], 'size-', ''))
    ..write(_shadows(tokens['shadow'] as Map<String, dynamic>));
  return DartFormatter(languageVersion: DartFormatter.latestLanguageVersion)
      .format(buf.toString());
}

String _camel(String kebab) {
  final parts = kebab.split('-');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

List<Map<String, dynamic>> _tokenList(Object? group) =>
    ((group! as Map<String, dynamic>)['tokens'] as List<dynamic>)
        .cast<Map<String, dynamic>>();

final _hex = RegExp(r'^#([0-9A-Fa-f]{6})$');
final _rgba = RegExp(
  r'^rgba\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*([0-9.]+)\s*\)$',
);

String _hex2(int v) => v.toRadixString(16).padLeft(2, '0').toUpperCase();

/// Resolves a colour string to a `Color(0x...)` literal. Throws on an
/// unknown format so a bad token never ships silently.
String _color(String raw) {
  final h = _hex.firstMatch(raw);
  if (h != null) return 'Color(0xFF${h.group(1)!.toUpperCase()})';
  final m = _rgba.firstMatch(raw);
  if (m != null) {
    final alpha = double.tryParse(m.group(4)!);
    if (alpha == null || alpha < 0 || alpha > 1) {
      throw FormatException('colour alpha outside 0..1', raw);
    }
    final a = (alpha * 255).round();
    final rgb = [1, 2, 3].map((i) {
      final v = int.parse(m.group(i)!);
      if (v > 255) throw FormatException('colour channel > 255', raw);
      return _hex2(v);
    }).join();
    return 'Color(0x${_hex2(a)}$rgb)';
  }
  throw FormatException('Unknown colour format', raw);
}

String _colors(Map<String, dynamic> color) {
  final tokens = _tokenList(color);
  final byName = {
    for (final t in tokens)
      t['name'] as String: t['value'] as Map<String, dynamic>,
  };
  String resolve(String name, String mode, [int depth = 0]) {
    final v = byName[name]![mode] as String;
    if (v.startsWith('{') && v.endsWith('}')) {
      final ref = v.substring(1, v.length - 1);
      if (!byName.containsKey(ref) || depth > 8) {
        throw FormatException('Bad colour reference', v);
      }
      return resolve(ref, mode, depth + 1);
    }
    return _color(v);
  }

  final b = StringBuffer('abstract final class KColors {\n');
  for (final t in tokens) {
    final name = t['name'] as String;
    b.writeln(
      'static const ${_camel(name)} = CupertinoDynamicColor.withBrightness( '
      'color: ${resolve(name, 'light')}, '
      'darkColor: ${resolve(name, 'dark')});',
    );
  }
  return (b..writeln('}')).toString();
}

double _px(Object? v) {
  final m = RegExp(r'^(-?[0-9.]+)px$').firstMatch('$v');
  if (m == null) throw FormatException('Expected px value', '$v');
  return double.parse(m.group(1)!);
}

String _num(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

String _text(Map<String, dynamic> type) {
  final b = StringBuffer('abstract final class KText {\n');
  for (final g
      in (type['groups'] as List<dynamic>).cast<Map<String, dynamic>>()) {
    for (final s
        in (g['styles'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      final name = s['name'] as String;
      final size = _px(s['fontSize']);
      final height = _px(s['lineHeight']) / size;
      final args = <String>[
        'fontSize: ${_num(size)}',
        'height: $height',
        'fontWeight: FontWeight.w${s['fontWeight']}',
        if (s['letterSpacing'] != null)
          'letterSpacing: ${_num(_px(s['letterSpacing']))}',
        if (name.startsWith('amount-'))
          'fontFeatures: [FontFeature.tabularFigures()]',
      ];
      b.writeln(
        'static const ${_camel(name)} = TextStyle(${args.join(', ')});',
      );
    }
  }
  return (b..writeln('}')).toString();
}

String _doubles(String cls, Object? group, String prefix, String newPrefix) {
  final b = StringBuffer('abstract final class $cls {\n');
  for (final t in _tokenList(group)) {
    final name = (t['name'] as String).replaceFirst(prefix, newPrefix);
    b.writeln(
      'static const double ${_camel(name)} = ${_num(_px(t['value']))};',
    );
  }
  return (b..writeln('}')).toString();
}

final _shadowRe = RegExp(
  r'^(-?[0-9.]+)(?:px)?\s+(-?[0-9.]+)(?:px)?\s+([0-9.]+)(?:px)?\s+(rgba\(.*\))$',
);

String _shadow(String raw) {
  final m = _shadowRe.firstMatch(raw);
  if (m == null) throw FormatException('Unknown shadow format', raw);
  return 'BoxShadow(offset: Offset(${_num(double.parse(m.group(1)!))}, '
      '${_num(double.parse(m.group(2)!))}), '
      'blurRadius: ${_num(double.parse(m.group(3)!))}, '
      'color: ${_color(m.group(4)!)})';
}

String _shadows(Map<String, dynamic> shadow) {
  final b = StringBuffer('''
/// A light and dark shadow pair; [of] picks by the ambient brightness.
class KShadow {
  const KShadow({required this.light, required this.dark});

  final BoxShadow light;
  final BoxShadow dark;

  BoxShadow of(BuildContext context) =>
      CupertinoTheme.brightnessOf(context) == Brightness.dark ? dark : light;
}

abstract final class KShadows {
''');
  for (final t in _tokenList(shadow)) {
    final v = t['value'] as Map<String, dynamic>;
    final shadowName = (t['name'] as String).replaceFirst('shadow-', '');
    b.writeln(
      'static const ${_camel(shadowName)}'
      ' = KShadow(light: ${_shadow(v['light'] as String)}, '
      'dark: ${_shadow(v['dark'] as String)});',
    );
  }
  return (b..writeln('}')).toString();
}
