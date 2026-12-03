import 'package:characters/characters.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/household/domain/profile.dart';

/// Display names of the two people, and which one owns this phone.
@immutable
class PayerNames {
  /// Creates names; an empty name falls back to "Person A" or "Person B".
  const new({required this.nameA, required this.nameB, this.self = Payer.a});

  /// Names and slot taken from [profile].
  factory fromProfile(Profile profile) => PayerNames(
    nameA: profile.nameA.trim(),
    nameB: profile.nameB.trim(),
    self: profile.selfSlot == 'B' ? Payer.b : Payer.a,
  );

  /// Person A's name as typed.
  final String nameA;

  /// Person B's name as typed.
  final String nameB;

  /// Who owns this phone; the default payer.
  final Payer self;

  /// "Sumit", "Sweta" or "Joint".
  String name(Payer payer) => switch (payer) {
    Payer.a => nameA.isEmpty ? 'Person A' : nameA,
    Payer.b => nameB.isEmpty ? 'Person B' : nameB,
    Payer.j => 'Joint',
  };

  /// "S" for A; "S" for B too unless it would equal A's, then "Sw"; "J" for
  /// Joint.
  String initials(Payer payer) {
    String first(String n) => n.characters.first.toUpperCase();
    final a = name(Payer.a);
    final b = name(Payer.b);
    return switch (payer) {
      Payer.a => first(a),
      Payer.b =>
        first(a) == first(b) && b.characters.length > 1
            ? '${first(b)}${b.characters.elementAt(1).toLowerCase()}'
            : first(b),
      Payer.j => 'J',
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PayerNames &&
      other.nameA == nameA &&
      other.nameB == nameB &&
      other.self == self;

  @override
  int get hashCode => Object.hash(nameA, nameB, self);
}
