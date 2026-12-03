import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/failure.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_cubit.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_state.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';

import '../../../support/forwarding_entries.dart';
import '../../../support/test_env.dart';

void main() {
  late EditEntryCubit cubit;

  Future<void> open(String id) async {
    cubit = getIt<EditEntryCubit>(param1: id);
    await cubit.load();
  }

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    final eating = await seeded('Eating out');
    await entriesRepo.create(
      expense(
        'dinner',
        categoryId: eating.id,
        rupees: 850,
        note: 'Swiggy dinner',
        payer: Payer.j,
      ),
    );
  });
  tearDown(() async {
    await cubit.close();
    await tearDownEnv();
  });

  test('loads the entry, clean', () async {
    await open('dinner');
    expect(cubit.state.status, EditEntryStatus.ready);
    expect(cubit.state.draft?.amount, Paise.fromRupees(850));
    expect(cubit.state.amountText, '850');
    expect(cubit.state.dirty, isFalse);
    expect(cubit.state.canSave, isFalse);
  });

  test('a missing id is not found', () async {
    await open('nope');
    expect(cubit.state.status, EditEntryStatus.notFound);
  });

  test('an edit makes it dirty; putting it back makes it clean', () async {
    await open('dinner');
    cubit.setNote('Friday dinner');
    expect(cubit.state.dirty, isTrue);
    expect(cubit.state.canSave, isTrue);
    cubit.setNote('Swiggy dinner');
    expect(cubit.state.dirty, isFalse);
  });

  test('dirty compares normalized dates, notes and amounts', () async {
    await open('dinner');
    // Same calendar day with a time of day, a padded note, same amount text.
    cubit
      ..setDate(DateTime(2026, 12, 3, 21, 42))
      ..setNote('  Swiggy dinner ')
      ..setAmountText('850.00');
    expect(cubit.state.dirty, isFalse);
    cubit.setDate(DateTime(2026, 12, 2, 23, 59));
    expect(cubit.state.dirty, isTrue);
  });

  test(
    'an unreadable amount blocks Save and keeps the last good value',
    () async {
      await open('dinner');
      cubit.setAmountText('8x');
      expect(cubit.state.amountValid, isFalse);
      expect(cubit.state.canSave, isFalse);
      expect(cubit.state.draft?.amount, Paise.fromRupees(850));
      cubit.setAmountText('900.50');
      expect(cubit.state.canSave, isTrue);
      expect(cubit.state.draft?.amount, const Paise(90050));
    },
  );

  test('Save writes the draft and finishes', () async {
    await open('dinner');
    final cat = await seeded('Groceries');
    cubit
      ..setCategory(cat)
      ..setPayer(Payer.b)
      ..setAmountText('900');
    await cubit.save();
    expect(cubit.state.status, EditEntryStatus.saved);
    final e = (await entriesRepo.watchById('dinner').first)!;
    expect(e.categoryId, cat.id);
    expect(e.payer, Payer.b);
    expect(e.amount, Paise.fromRupees(900));
  });

  test('a transfer is never saved, even with an edit forced in', () async {
    await entriesRepo.create(
      expense('settle', categoryId: 'x', rupees: 850).copyWith(
        kind: Kind.transfer,
        categoryId: null,
        paymentMode: null,
        payee: Payer.b,
      ),
    );
    await open('settle');
    cubit.setNote('hacked');
    expect(cubit.state.canSave, isTrue);
    await cubit.save();
    expect(cubit.state.status, EditEntryStatus.ready);
    expect((await entriesRepo.watchById('settle').first)!.note, isNull);
  });

  test('Save does nothing when nothing changed', () async {
    await open('dinner');
    await cubit.save();
    expect(cubit.state.status, EditEntryStatus.ready);
  });

  test('delete is soft with an Undo that restores the same id', () async {
    await open('dinner');
    await cubit.delete();
    expect(cubit.state.status, EditEntryStatus.deleted);
    expect(await entriesRepo.watchById('dinner').first, isNull);
    expect(toasts.state?.message, 'Deleted ₹850 Swiggy dinner');
    toasts.runAction();
    await pumpEventQueue();
    final back = await entriesRepo.watchById('dinner').first;
    expect(back?.id, 'dinner');
    expect(back?.note, 'Swiggy dinner');
  });

  group('failures', () {
    late ForwardingEntries fwd;

    EditEntryCubit make() => cubit = EditEntryCubit(
      'dinner',
      fwd,
      categoriesRepo,
      getIt<ProfileRepository>(),
      toasts,
      getIt<Clock>(),
      getIt<RecurringRepository>(),
      getIt<IdGenerator>(),
      getIt<GenerateRecurring>(),
    );

    setUp(() => fwd = ForwardingEntries(entriesRepo));

    test('Save after the entry was deleted elsewhere says so', () async {
      make();
      await cubit.load();
      cubit.setNote('Friday dinner');
      await entriesRepo.softDelete('dinner');
      await cubit.save();
      expect(cubit.state.status, EditEntryStatus.notFound);
      expect(toasts.state?.message, 'This entry was deleted');
      expect(toasts.state?.kind, ToastKind.failed);
    });

    test('Save that fails keeps the form editable with a toast', () async {
      make();
      await cubit.load();
      cubit.setNote('Friday dinner');
      fwd.onUpdate = (_) async => const Err<void>(ValidationFailure('no'));
      await cubit.save();
      expect(cubit.state.status, EditEntryStatus.ready);
      expect(cubit.state.dirty, isTrue);
      expect(toasts.state?.message, 'Couldn’t save. Try again.');
      fwd.onUpdate = (_) async => throw StateError('disk');
      await cubit.save();
      expect(cubit.state.status, EditEntryStatus.ready);
      expect(toasts.state?.kind, ToastKind.failed);
    });

    test('a read error closes the page with a toast', () async {
      fwd.onWatchById = (_) => Stream.error(StateError('disk'));
      make();
      await cubit.load();
      expect(cubit.state.status, EditEntryStatus.notFound);
      expect(toasts.state?.kind, ToastKind.failed);
    });

    test('closing while load runs emits nothing and shows no toast', () async {
      make();
      final loading = cubit.load();
      await cubit.close();
      await loading;
      expect(toasts.state, isNull);
    });

    test('a second delete while one runs does nothing', () async {
      make();
      await cubit.load();
      var calls = 0;
      fwd.onSoftDelete = (id) async {
        calls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await entriesRepo.softDelete(id);
      };
      final first = cubit.delete();
      expect(cubit.state.status, EditEntryStatus.deleting);
      await cubit.delete();
      await first;
      expect(calls, 1);
      expect(cubit.state.status, EditEntryStatus.deleted);
    });

    test('a failed delete returns to ready with a toast', () async {
      make();
      await cubit.load();
      fwd.onSoftDelete = (_) async => throw StateError('disk');
      await cubit.delete();
      expect(cubit.state.status, EditEntryStatus.ready);
      expect(toasts.state?.message, 'Couldn’t delete. Try again.');
      expect(await entriesRepo.watchById('dinner').first, isNotNull);
    });
  });
}
