import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_bloc.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_event.dart';
import 'package:kharcha/features/entries/presentation/bloc/add_entry_state.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_cubit.dart';
import 'package:kharcha/features/entries/presentation/cubit/edit_entry_state.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/recurring/domain/use_cases/occurrences.dart';

import '../../support/forwarding_entries.dart';
import '../../support/test_env.dart';

// Today is 3 Dec 2026.
void main() {
  setUp(() => setUpEnv(nameA: 'Sumit', nameB: 'Sweta'));
  tearDown(tearDownEnv);

  Future<List<RecurringRule>> rules() =>
      getIt<RecurringRepository>().watchAll().first;

  group('Add with Repeat every month', () {
    late AddEntryBloc bloc;
    tearDown(() => bloc.close());

    Future<void> saveRent({
      required bool repeat,
      DateTime? on,
      AddEntryBloc? custom,
    }) async {
      bloc = (custom ?? getIt<AddEntryBloc>())
        ..add(AddEntryStarted(Kind.expense, repeat: repeat));
      await bloc.stream.firstWhere((s) => s.categories.isNotEmpty);
      final rent = await seeded('Rent');
      bloc
        ..add(const AddEntryDigit('1'))
        ..add(const AddEntryDigit('0'))
        ..add(const AddEntryDigit('0'))
        ..add(AddEntryCategoryChosen(rent))
        ..add(const AddEntryNoteChanged('Rent'));
      if (on != null) bloc.add(AddEntryDateChanged(on));
      await pumpEventQueue();
      // Saved, or back to editing when the write failed.
      final done = bloc.stream.firstWhere(
        (s) =>
            s.status == AddEntryStatus.saved ||
            s.status == AddEntryStatus.editing,
      );
      bloc.add(const AddEntrySaved());
      await done;
    }

    test('off: no rule', () async {
      await saveRent(repeat: false);
      expect(await rules(), isEmpty);
      expect(
        (await entriesRepo.watchAll().first).single.recurringRuleId,
        isNull,
      );
    });

    test('on: a rule from the entry, linked, starting next month', () async {
      await saveRent(repeat: true);
      final rule = (await rules()).single;
      expect(rule.dayOfMonth, 3);
      expect(rule.startsOn, DateTime.utc(2027));
      expect(rule.template.amount, Paise.fromRupees(100));
      expect(rule.template.note, 'Rent');
      final e = (await entriesRepo.watchAll().first).single;
      expect(e.recurringRuleId, rule.id);
      expect(e.source, EntrySource.app, reason: 'the user typed this one');
    });

    test('on, back-dated: the months since show at once', () async {
      await saveRent(repeat: true, on: DateTime.utc(2026, 9, 5));
      final all = await entriesRepo.watchAll().first;
      expect(
        all.map(
          (e) =>
              '${e.occurredOn.month}${e.source == EntrySource.app ? "" : "r"}',
        ),
        unorderedEquals(['9', '10r', '11r']),
      );
    });

    test('Undo removes the entry and its rule', () async {
      await saveRent(repeat: true);
      await toasts.state!.onAction!();
      expect(await entriesRepo.watchAll().first, isEmpty);
      expect(await rules(), isEmpty);
    });

    test('Undo of a back-dated save removes the months it filled in', () async {
      await saveRent(repeat: true, on: DateTime.utc(2026, 9, 5));
      expect(await entriesRepo.watchAll().first, hasLength(3));
      await toasts.state!.onAction!();
      expect(await entriesRepo.watchAll().first, isEmpty);
      expect(await rules(), isEmpty);
    });

    test('a failed entry write leaves no rule behind', () async {
      final fwd = _FailingCreate(entriesRepo);
      bloc = AddEntryBloc(
        fwd,
        categoriesRepo,
        getIt(),
        getIt(),
        getIt(),
        toasts,
        getIt(),
        getIt(),
      );
      await saveRent(repeat: true, custom: bloc);
      expect(bloc.state.status, AddEntryStatus.editing);
      expect(await rules(), isEmpty);
    });
  });

  group('Edit with Repeat every month', () {
    late EditEntryCubit cubit;
    tearDown(() => cubit.close());

    Future<void> open(String id) async {
      cubit = getIt<EditEntryCubit>(param1: id);
      await cubit.load();
    }

    Future<void> seed({String? ruleId}) async {
      final eating = await seeded('Eating out');
      await entriesRepo.create(
        expense(
          'e',
          categoryId: eating.id,
          rupees: 850,
          note: 'Dinner',
        ).copyWith(recurringRuleId: ruleId),
      );
    }

    test('toggle on makes it dirty, saves a linked rule', () async {
      await seed();
      await open('e');
      expect(cubit.state.repeat, isFalse);
      expect(cubit.state.dirty, isFalse);
      cubit.setRepeat(repeat: true);
      expect(cubit.state.dirty, isTrue);
      expect(cubit.state.canSave, isTrue);
      cubit.setRepeat(repeat: false);
      expect(cubit.state.dirty, isFalse);
      cubit.setRepeat(repeat: true);
      await cubit.save();
      expect(cubit.state.status, EditEntryStatus.saved);
      final rule = (await rules()).single;
      expect(rule.template.amount, Paise.fromRupees(850));
      expect(
        (await entriesRepo.watchById('e').first)!.recurringRuleId,
        rule.id,
      );
    });

    test('toggle off deletes the rule, keeps generated entries', () async {
      await seed();
      await open('e');
      cubit.setRepeat(repeat: true);
      await cubit.save();
      final ruleId = (await rules()).single.id;
      await cubit.close();
      // 3 Dec 2026 is the same day, so nothing was generated; add one by hand.
      await entriesRepo.create(
        occurrenceEntry((await rules()).single, const MonthKey(2027, 1), 'gen'),
      );
      await open('e');
      expect(cubit.state.repeat, isTrue, reason: 'linked to a live rule');
      expect(cubit.state.dirty, isFalse);
      cubit.setRepeat(repeat: false);
      await cubit.save();
      expect(await rules(), isEmpty);
      expect(
        (await entriesRepo.watchById('e').first)!.recurringRuleId,
        ruleId,
        reason: 'the link stays, so the glyph and a later re-enable agree',
      );
      expect(
        (await entriesRepo.watchById('gen').first)!.recurringRuleId,
        ruleId,
      );
    });

    test('off, save, on, save on an old month adds no duplicate', () async {
      final eating = await seeded('Eating out');
      final rule = RecurringRule(
        id: 'r',
        householdId: 'h',
        template: RecurringTemplate(
          kind: Kind.expense,
          amount: Paise.fromRupees(500),
          payer: Payer.a,
          categoryId: eating.id,
        ),
        dayOfMonth: 5,
        startsOn: DateTime.utc(2026, 10),
      );
      await getIt<RecurringRepository>().upsert(rule);
      await getIt<GenerateRecurring>()();
      final oct = getIt<IdGenerator>().recurringId(
        'r',
        const MonthKey(2026, 10),
      );
      expect(await entriesRepo.watchAll().first, hasLength(2));

      await open(oct);
      cubit.setRepeat(repeat: false);
      await cubit.save();
      expect(await rules(), isEmpty);
      await cubit.close();

      await open(oct);
      expect(cubit.state.repeat, isFalse);
      cubit.setRepeat(repeat: true);
      await cubit.save();
      expect(cubit.state.status, EditEntryStatus.saved);

      expect((await rules()).single.id, 'r', reason: 'same rule, same ids');
      final months = [
        for (final e in await entriesRepo.watchAll().first)
          MonthKey.fromDate(e.occurredOn),
      ];
      expect(
        months,
        unorderedEquals([const MonthKey(2026, 10), const MonthKey(2026, 11)]),
      );
    });

    test('on for a back-dated entry does not back-fill', () async {
      final eating = await seeded('Eating out');
      await entriesRepo.create(
        expense('old', categoryId: eating.id, on: DateTime.utc(2026, 9, 5)),
      );
      await open('old');
      cubit.setRepeat(repeat: true);
      await cubit.save();
      expect((await rules()).single.startsOn, DateTime.utc(2027));
      expect(await entriesRepo.watchAll().first, hasLength(1));
    });

    test('a link to a deleted rule opens with the toggle off', () async {
      await seed(ruleId: 'gone');
      await open('e');
      expect(cubit.state.repeat, isFalse);
      expect(cubit.state.dirty, isFalse);
    });

    test('a failed save leaves no rule behind', () async {
      await seed();
      final fwd = ForwardingEntries(entriesRepo)
        ..onUpdate = (_) async => throw StateError('disk');
      cubit = EditEntryCubit(
        'e',
        fwd,
        categoriesRepo,
        getIt(),
        toasts,
        getIt(),
        getIt(),
        getIt(),
        getIt(),
      );
      await cubit.load();
      cubit.setRepeat(repeat: true);
      await cubit.save();
      expect(cubit.state.status, EditEntryStatus.ready);
      expect(await rules(), isEmpty);
    });

    test('a transfer cannot be saved or repeated', () async {
      await entriesRepo.create(
        Entry(
          id: 't',
          householdId: 'h',
          kind: Kind.transfer,
          amount: Paise.fromRupees(850),
          occurredOn: DateTime.utc(2026, 12, 3),
          payer: Payer.a,
          payee: Payer.b,
        ),
      );
      await open('t');
      cubit.setRepeat(repeat: true);
      await cubit.save();
      expect(await rules(), isEmpty);
    });
  });
}

class _FailingCreate extends ForwardingEntries {
  new(super.inner);

  @override
  Future<void> create(Entry entry) async => throw StateError('disk');

  @override
  Future<Result<void>> update(Entry entry) async => throw StateError('disk');

  @override
  Future<void> createWithRule(Entry entry, RecurringRule rule) async =>
      throw StateError('disk');
}
