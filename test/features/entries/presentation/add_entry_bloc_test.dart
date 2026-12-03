import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/core/toast/toast.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_bloc.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_event.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_state.dart';
import 'package:kharcha/features/household/domain/profile.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';

import '../../../support/forwarding_entries.dart';
import '../../../support/test_env.dart';

void main() {
  const dec = MonthKey(2026, 12);
  late AddEntryBloc bloc;

  setUp(() async {
    await setUpEnv(nameA: 'Sumit', nameB: 'Sweta');
    bloc = getIt<AddEntryBloc>();
  });
  tearDown(() async {
    await bloc.close();
    await tearDownEnv();
  });

  Future<void> start([Kind kind = Kind.expense]) async {
    bloc.add(AddEntryStarted(kind));
    await bloc.stream.firstWhere((s) => s.categories.isNotEmpty);
  }

  Future<void> type(String digits) async {
    for (final d in digits.split('')) {
      bloc.add(AddEntryDigit(d));
    }
    await pumpEventQueue();
  }

  test('starts with this phone, last payment mode and today', () async {
    final p = await profile();
    await start();
    expect(bloc.state.payer, Payer.a);
    expect(bloc.state.paymentMode, p.lastPaymentMode);
    expect(bloc.state.date, DateTime.utc(2026, 12, 3));
    expect(bloc.state.categories, hasLength(13));
  });

  test('keypad groups digits Indian style and ignores leading zeros', () async {
    await start();
    await type('0');
    await type('00');
    expect(bloc.state.digits, '');
    expect(bloc.state.amountDisplay, '0');
    await type('149000');
    expect(bloc.state.amountDisplay, '1,49,000');
    bloc.add(const AddEntryBackspace());
    await pumpEventQueue();
    expect(bloc.state.amountDisplay, '14,900');
    await type('00');
    expect(bloc.state.digits, '1490000');
  });

  test('caps the amount at nine digits', () async {
    await start();
    await type('1234567890');
    expect(bloc.state.digits, '123456789');
  });

  test('Save reads "Enter an amount" at 0 and stays disabled', () async {
    await start();
    expect(bloc.state.saveLabel, 'Enter an amount');
    expect(bloc.state.canSave, isFalse);
    bloc.add(AddEntryCategoryChosen(await seeded('Groceries')));
    await pumpEventQueue();
    expect(bloc.state.saveLabel, 'Enter an amount');
    expect(bloc.state.canSave, isFalse);
  });

  test('an amount without a category asks for one', () async {
    await start();
    await type('1450');
    expect(bloc.state.saveLabel, 'Choose a category');
    expect(bloc.state.canSave, isFalse);
    bloc.add(AddEntryCategoryChosen(await seeded('Groceries')));
    await pumpEventQueue();
    expect(bloc.state.saveLabel, 'Save · ₹1,450');
    expect(bloc.state.canSave, isTrue);
  });

  test('two fast taps on Save write one entry', () async {
    await start();
    await type('1450');
    bloc
      ..add(AddEntryCategoryChosen(await seeded('Groceries')))
      ..add(const AddEntrySaved())
      ..add(const AddEntrySaved());
    await bloc.stream.firstWhere((s) => s.status == AddEntryStatus.saved);
    await pumpEventQueue();
    final entries = await entriesRepo.watchMonth(dec).first;
    expect(entries, hasLength(1));
    expect(entries.single.amount, Paise.fromRupees(1450));
    expect(entries.single.occurredOn, DateTime.utc(2026, 12, 3));
    expect(entries.single.payer, Payer.a);
    expect(entries.single.split, Split.both);
    expect(entries.single.paymentMode, 'UPI');
  });

  test('toast says what was saved; Undo soft-deletes that entry', () async {
    await start();
    await type('1450');
    bloc
      ..add(AddEntryCategoryChosen(await seeded('Groceries')))
      ..add(const AddEntrySaved());
    await bloc.stream.firstWhere((s) => s.status == AddEntryStatus.saved);
    expect(toasts.state?.message, 'Saved ₹1,450 to Groceries');
    expect(toasts.state?.actionLabel, 'Undo');
    toasts.runAction();
    await pumpEventQueue();
    expect(await entriesRepo.watchMonth(dec).first, isEmpty);
  });

  test('stores the payment mode last used', () async {
    await start();
    await type('100');
    bloc
      ..add(AddEntryCategoryChosen(await seeded('Bills')))
      ..add(const AddEntryPaymentModeChanged('Cash'))
      ..add(const AddEntrySaved());
    await bloc.stream.firstWhere((s) => s.status == AddEntryStatus.saved);
    expect((await profile()).lastPaymentMode, 'Cash');
  });

  test('income saves with its source, no category, no payment mode', () async {
    await start(Kind.income);
    await type('92000');
    expect(bloc.state.saveLabel, 'Choose a source');
    bloc
      ..add(const AddEntrySourceChosen('Salary'))
      ..add(const AddEntryNoteChanged('  December  '))
      ..add(const AddEntrySaved());
    await bloc.stream.firstWhere((s) => s.status == AddEntryStatus.saved);
    final e = (await entriesRepo.watchMonth(dec).first).single;
    expect(e.kind, Kind.income);
    expect(e.incomeSource, 'Salary');
    expect(e.categoryId, isNull);
    expect(e.paymentMode, isNull);
    expect(e.note, 'December');
    expect(toasts.state?.message, 'Saved +₹92,000 as Salary');
  });

  test('chips are ordered by use, then by category order', () async {
    final bills = await seeded('Bills');
    final transport = await seeded('Transport');
    for (final (i, c) in [bills, transport, transport].indexed) {
      await entriesRepo.create(expense('e$i', categoryId: c.id));
    }
    await start();
    final names = bloc.state.categories.map((c) => c.shortName).toList();
    expect(names.take(2), ['Transport', 'Bills']);
    expect(names[2], 'Rent');
  });

  test('a save that crosses the category budget says so', () async {
    final transport = await seeded('Transport'); // ₹1,000 a month
    await entriesRepo.create(
      expense('e1', categoryId: transport.id, rupees: 900),
    );
    await start();
    await type('200');
    bloc
      ..add(AddEntryCategoryChosen(transport))
      ..add(const AddEntrySaved());
    final done = await bloc.stream.firstWhere(
      (s) => s.status == AddEntryStatus.saved,
    );
    expect(done.pushedOverBudget, isTrue);
  });

  test('a save inside the budget does not', () async {
    final transport = await seeded('Transport');
    await start();
    await type('200');
    bloc
      ..add(AddEntryCategoryChosen(transport))
      ..add(const AddEntrySaved());
    final done = await bloc.stream.firstWhere(
      (s) => s.status == AddEntryStatus.saved,
    );
    expect(done.pushedOverBudget, isFalse);
  });

  blocTest<AddEntryBloc, AddEntryState>(
    'repeat is held on the bloc',
    build: () => bloc,
    act: (b) => b.add(const AddEntryRepeatChanged(repeat: true)),
    expect: () => [
      isA<AddEntryState>().having((s) => s.repeat, 'repeat', true),
    ],
  );

  group('failures', () {
    AddEntryBloc make(EntriesRepository entries, ProfileRepository profiles) =>
        AddEntryBloc(
          entries,
          categoriesRepo,
          profiles,
          getIt<IdGenerator>(),
          getIt<Clock>(),
          toasts,
          getIt<RecurringRepository>(),
          getIt<GenerateRecurring>(),
        );

    test('a failed profile save does not fail (or repeat) the entry', () async {
      await bloc.close();
      bloc = make(entriesRepo, _SaveFails(getIt<ProfileRepository>()));
      await start();
      await type('100');
      bloc
        ..add(AddEntryCategoryChosen(await seeded('Bills')))
        ..add(const AddEntryPaymentModeChanged('Cash'))
        ..add(const AddEntrySaved());
      await bloc.stream.firstWhere((s) => s.status == AddEntryStatus.saved);
      expect(await entriesRepo.watchMonth(dec).first, hasLength(1));
      expect(toasts.state?.kind, ToastKind.done);
    });

    test('a save that fails says so and stays open', () async {
      final fwd = ForwardingEntries(entriesRepo);
      await bloc.close();
      bloc = make(_CreateFails(fwd), getIt<ProfileRepository>());
      await start();
      await type('100');
      bloc
        ..add(AddEntryCategoryChosen(await seeded('Bills')))
        ..add(const AddEntrySaved());
      await pumpEventQueue();
      expect(bloc.state.status, AddEntryStatus.editing);
      expect(toasts.state?.kind, ToastKind.failed);
    });

    test('a failed start closes the sheet with a toast', () async {
      final fwd = ForwardingEntries(entriesRepo)
        ..onWatchAll = () => Stream.error(StateError('disk'));
      await bloc.close();
      bloc = make(fwd, getIt<ProfileRepository>())
        ..add(const AddEntryStarted(Kind.expense));
      await bloc.stream.firstWhere(
        (s) => s.status == AddEntryStatus.failedToOpen,
      );
      expect(toasts.state?.kind, ToastKind.failed);
    });
  });
}

class _SaveFails implements ProfileRepository {
  new(this.inner);
  final ProfileRepository inner;

  @override
  Future<Profile> ensureProfile() => inner.ensureProfile();

  @override
  Stream<Profile> watch() => inner.watch();

  @override
  Future<void> save(Profile profile) async => throw StateError('disk');
}

class _CreateFails extends ForwardingEntries {
  new(ForwardingEntries inner) : super(inner.inner);

  @override
  Future<void> create(Entry entry) async => throw StateError('disk');
}
