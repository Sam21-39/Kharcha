import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile.dart';

void main() {
  const names = PayerNames(nameA: 'Sumit', nameB: 'Sweta');

  test('names and initials, B gets two letters when it would repeat A', () {
    expect(names.name(Payer.a), 'Sumit');
    expect(names.name(Payer.j), 'Joint');
    expect(names.initials(Payer.a), 'S');
    expect(names.initials(Payer.b), 'Sw');
    expect(names.initials(Payer.j), 'J');
    expect(
      const PayerNames(nameA: 'Sumit', nameB: 'Anil').initials(Payer.b),
      'A',
    );
  });

  test('empty names fall back to Person A and Person B', () {
    const empty = PayerNames(nameA: '', nameB: '');
    expect(empty.name(Payer.a), 'Person A');
    expect(empty.name(Payer.b), 'Person B');
    expect(empty.initials(Payer.a), 'P');
    expect(empty.initials(Payer.b), 'Pe');
  });

  test('built from the profile; the self slot picks the default payer', () {
    final p = PayerNames.fromProfile(
      const Profile(
        householdId: 'h',
        selfSlot: 'B',
        nameA: ' Sumit ',
        nameB: 'Sweta',
      ),
    );
    expect(p.self, Payer.b);
    expect(p.nameA, 'Sumit');
    expect(p, const PayerNames(nameA: 'Sumit', nameB: 'Sweta', self: Payer.b));
  });

  test('initials take a whole character, not half an emoji', () {
    const emoji = PayerNames(nameA: '😀Sam', nameB: '😀Zed');
    expect(emoji.initials(Payer.a), '😀');
    // Same first character: B gets two, both whole.
    expect(emoji.initials(Payer.b), '😀z');
    const accent = PayerNames(nameA: 'Élan', nameB: 'Bo');
    expect(accent.initials(Payer.a), 'É');
  });
}
