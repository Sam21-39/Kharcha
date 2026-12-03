/// What an entry records.
enum Kind {
  /// Money spent.
  expense('expense'),

  /// Money received.
  income('income'),

  /// Settle-up payment between the two people.
  transfer('transfer');

  new(this.db);

  /// Stored and synced value.
  final String db;

  /// Parses a stored [value].
  static Kind fromDb(String value) => values.firstWhere((k) => k.db == value);
}
