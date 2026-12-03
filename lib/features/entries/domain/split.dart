/// Whether a spend is shared.
enum Split {
  /// Shared 50/50.
  both('both'),

  /// Only the payer's own.
  self('self');

  new(this.db);

  /// Stored and synced value.
  final String db;

  /// Parses a stored [value].
  static Split fromDb(String value) => values.firstWhere((s) => s.db == value);
}
