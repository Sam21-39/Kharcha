/// Money as whole paise. Never a double.
extension type const Paise(int value) {
  /// Whole [rupees] as paise.
  factory fromRupees(int rupees) => Paise(rupees * 100);

  /// Zero rupees.
  static const zero = Paise(0);

  /// Sum of two amounts.
  Paise operator +(Paise other) => Paise(value + other.value);

  /// Difference of two amounts.
  Paise operator -(Paise other) => Paise(value - other.value);

  /// Negated amount.
  Paise operator -() => Paise(-value);

  /// Integer division by [divisor], truncating toward zero.
  Paise operator ~/(int divisor) => Paise(value ~/ divisor);

  /// Whether this is smaller than [other].
  bool operator <(Paise other) => value < other.value;

  /// Whether this is smaller than or equal to [other].
  bool operator <=(Paise other) => value <= other.value;

  /// Whether this is larger than [other].
  bool operator >(Paise other) => value > other.value;

  /// Whether this is larger than or equal to [other].
  bool operator >=(Paise other) => value >= other.value;

  /// Absolute value.
  Paise abs() => Paise(value.abs());
}

/// Summing helper for lists of [Paise].
extension PaiseSum on Iterable<Paise> {
  /// Total of all elements, [Paise.zero] when empty.
  Paise get sum => fold(Paise.zero, (a, b) => a + b);
}
