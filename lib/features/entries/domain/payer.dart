/// Who paid (or, for a transfer, who sent).
enum Payer {
  /// Person A, solid badge.
  a('A'),

  /// Person B, outlined badge.
  b('B'),

  /// Joint.
  j('J');

  new(this.db);

  /// Stored and synced value.
  final String db;

  /// Parses a stored [value].
  static Payer fromDb(String value) => values.firstWhere((p) => p.db == value);
}
