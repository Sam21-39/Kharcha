/// Budget group of a category. UI labels: Needs, Wants, Savings.
enum CategoryGroup {
  /// Needs.
  essential('essential'),

  /// Wants.
  lifestyle('lifestyle'),

  /// Money set aside; excluded from spending.
  savings('savings');

  new(this.db);

  /// Stored and synced value.
  final String db;

  /// Parses a stored [value].
  static CategoryGroup fromDb(String value) =>
      values.firstWhere((g) => g.db == value);
}
