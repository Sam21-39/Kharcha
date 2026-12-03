// Generates lib/core/design/k_icons.g.dart from tool/icons.txt.
//
//   fvm dart run tool/gen_icons.dart [icons.txt] [output.dart]
import 'dart:io';

import 'package:dart_style/dart_style.dart';

const _defaultIn = 'tool/icons.txt';
const _defaultOut = 'lib/core/design/k_icons.g.dart';

/// Runs the generator. Returns the process exit code.
int run(List<String> args) {
  final input = args.isNotEmpty ? args[0] : _defaultIn;
  final output = args.length > 1 ? args[1] : _defaultOut;
  try {
    final names = File(input)
        .readAsLinesSync()
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    File(output).writeAsStringSync(generate(names));
    return 0;
  } on Object catch (e) {
    stderr.writeln('gen_icons failed: $e');
    return 1;
  }
}

void main(List<String> args) => exitCode = run(args);

final _valid = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

String _camel(String kebab) {
  final parts = kebab.split('-');
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

/// Builds the formatted `KIcons` enum for [names].
String generate(List<String> names) {
  if (names.isEmpty) throw const FormatException('No icon names');
  final seen = <String>{};
  for (final n in names) {
    if (!_valid.hasMatch(n)) throw FormatException('Invalid icon name', n);
    if (!seen.add(n)) throw FormatException('Duplicate icon name', n);
  }
  const fallback = 'ellipsis-horizontal-circle';
  if (!seen.contains(fallback)) {
    throw const FormatException('Missing fallback icon', fallback);
  }
  final values = names.map((n) => "${_camel(n)}('$n')").join(',\n');
  final src =
      '''
// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: tool/icons.txt. Run: fvm dart run tool/gen_icons.dart
enum KIcons {
$values;

  const KIcons(this.file);

  final String file;

  String get asset => 'assets/icons/heroicons/\$file.svg';

  /// Maps a stored icon name to an enum value; unknown names fall back to
  /// `ellipsis-horizontal-circle`.
  static KIcons byName(String name) => values.firstWhere(
    (i) => i.file == name,
    orElse: () => ${_camel(fallback)},
  );
}
''';
  return DartFormatter(languageVersion: DartFormatter.latestLanguageVersion)
      .format(src);
}
