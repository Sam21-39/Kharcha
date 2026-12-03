import 'dart:convert';

import 'package:drift/drift.dart';

/// Columns that are `jsonb` or an array on the server and JSON text locally.
const _jsonColumns = {'template', 'skipped_months'};

/// [row] of [table] as the snake_case JSON map the server uses, every column
/// present, nulls included. Timestamps are UTC ISO-8601; `template` and
/// `skipped_months` are real JSON values, not strings holding JSON.
Map<String, Object?> rowToJson(
  TableInfo<Table, Object?> table,
  Insertable<Object?> row,
) {
  final values = row.toColumns(false);
  return {
    for (final c in table.$columns)
      c.$name: _encode(c.$name, (values[c.$name]! as Variable<Object>).value),
  };
}

/// Inverse of [rowToJson]: every column of [table] from [json]. Accepts
/// timestamps with `Z` or `+00:00`. A missing column is an error.
///
/// The result is `Insertable<Never>` so it fits any table's row type: drift
/// checks the type argument at runtime, and `Never` is a subtype of all.
RawValuesInsertable<Never> rowFromJson(
  TableInfo<Table, dynamic> table,
  Map<String, Object?> json,
) {
  return RawValuesInsertable<Never>({
    for (final c in table.$columns)
      c.$name: _variable(c, _decode(c.$name, json.containsKey(c.$name), json)),
  });
}

Object? _encode(String name, Object? v) {
  if (v == null) return null;
  if (v is DateTime) return v.toUtc().toIso8601String();
  if (_jsonColumns.contains(name)) return jsonDecode(v as String);
  return v;
}

Object? _decode(String name, bool present, Map<String, Object?> json) {
  if (!present) throw FormatException('missing column $name');
  final v = json[name];
  if (v == null) return null;
  if (_jsonColumns.contains(name)) return jsonEncode(v);
  return v;
}

Variable<Object> _variable(GeneratedColumn<Object> c, Object? v) {
  if (v == null) return const Variable<Object>(null);
  return switch (c.type) {
    DriftSqlType.dateTime => Variable<DateTime>(
      DateTime.parse(v as String).toUtc(),
    ),
    DriftSqlType.bool => Variable<bool>(v as bool),
    DriftSqlType.int => Variable<int>(v as int),
    DriftSqlType.string => Variable<String>(v as String),
    _ => throw UnsupportedError('column ${c.$name}: ${c.type}'),
  };
}
