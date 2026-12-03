import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/app/di/injection.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/data/entries_dao.dart';
import 'package:kharcha/features/entries/data/entries_repository_impl.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/recurring/data/recurring_dao.dart';
import 'package:kharcha/features/recurring/data/recurring_repository_impl.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';

import '../../support/test_env.dart';

RecurringRule rule(
  String id, {
  int day = 10,
  Kind kind = Kind.expense,
  DateTime? startsOn,
  DateTime? endsOn,
  List<MonthKey> skipped = const [],
  bool paused = false,
}) => RecurringRule(
  id: id,
  householdId: 'h',
  template: RecurringTemplate(
    kind: kind,
    amount: Paise.fromRupees(1199),
    payer: Payer.b,
    categoryId: kind == Kind.expense ? 'cat' : null,
    incomeSource: kind == Kind.income ? 'Salary' : null,
    paymentMode: kind == Kind.expense ? 'Auto-debit' : null,
  ),
  dayOfMonth: day,
  startsOn: startsOn ?? DateTime.utc(2026, 10),
  endsOn: endsOn,
  skippedMonths: skipped,
  paused: paused,
);

GenerateRecurring generator(DateTime now) => GenerateRecurring(
  getIt<RecurringRepository>(),
  entriesRepo,
  getIt<IdGenerator>(),
  Clock.fixed(now),
);

void main() {
  setUp(setUpEnv);
  tearDown(tearDownEnv);

  RecurringRepository rules() => getIt<RecurringRepository>();
  Future<List<String>> dates() async => [
    for (final e in await entriesRepo.watchAll().first)
      '${e.occurredOn.toIso8601String().substring(0, 10)} ${e.kind.db}',
  ]..sort();
  Future<int> outbox() => getIt<AppDatabase>()
      .select(getIt<AppDatabase>().outbox)
      .get()
      .then((r) => r.length);

  test('adds one entry per due month, from the template', () async {
    await rules().upsert(rule('r1'));
    final added = await generator(DateTime(2026, 12, 10))();
    expect(added, 3);
    expect(await dates(), [
      '2026-10-10 expense',
      '2026-11-10 expense',
      '2026-12-10 expense',
    ]);
    final e = (await entriesRepo.watchAll().first).first;
    expect(e.source, EntrySource.recurring);
    expect(e.recurringRuleId, 'r1');
    expect(e.amount, Paise.fromRupees(1199));
    expect(e.paymentMode, 'Auto-debit');
    expect(
      e.id,
      getIt<IdGenerator>().recurringId('r1', const MonthKey(2026, 12)),
    );
  });

  test('running twice adds nothing, and queues nothing', () async {
    await rules().upsert(rule('r1'));
    final gen = generator(DateTime(2026, 12, 10));
    expect(await gen(), 3);
    final queued = await outbox();
    expect(await gen(), 0);
    expect(await outbox(), queued);
    expect(await entriesRepo.watchAll().first, hasLength(3));
  });

  test('entries and outbox rows come together', () async {
    await rules().upsert(rule('r1'));
    final before = await outbox();
    await generator(DateTime(2026, 12, 10))();
    expect(await outbox() - before, 3);
  });

  test('a deleted occurrence is never recreated', () async {
    await rules().upsert(rule('r1'));
    final gen = generator(DateTime(2026, 12, 10));
    await gen();
    final id = getIt<IdGenerator>().recurringId('r1', const MonthKey(2026, 11));
    await entriesRepo.softDelete(id);
    expect(await gen(), 0);
    expect(await dates(), ['2026-10-10 expense', '2026-12-10 expense']);
  });

  test('an edited occurrence is not overwritten', () async {
    await rules().upsert(rule('r1'));
    final gen = generator(DateTime(2026, 12, 10));
    await gen();
    final id = getIt<IdGenerator>().recurringId('r1', const MonthKey(2026, 12));
    final e = (await entriesRepo.watchById(id).first)!;
    await entriesRepo.update(e.copyWith(amount: Paise.fromRupees(5)));
    await gen();
    expect(
      (await entriesRepo.watchById(id).first)!.amount,
      Paise.fromRupees(5),
    );
  });

  test('month rollover: the next month adds only the next entry', () async {
    await rules().upsert(rule('r1', startsOn: DateTime.utc(2026, 12)));
    expect(await generator(DateTime(2026, 12, 31))(), 1);
    expect(await generator(DateTime(2027, 1, 9))(), 0);
    expect(await generator(DateTime(2027, 1, 10))(), 1);
    expect(await dates(), ['2026-12-10 expense', '2027-01-10 expense']);
  });

  test('day 28 in a leap February', () async {
    await rules().upsert(rule('r1', day: 28, startsOn: DateTime.utc(2028)));
    await generator(DateTime(2028, 2, 28))();
    expect(await dates(), ['2028-01-28 expense', '2028-02-28 expense']);
  });

  test('skipped months, paused rules and ends_on are honoured', () async {
    await rules().upsert(rule('skip', skipped: [const MonthKey(2026, 11)]));
    await rules().upsert(rule('paused', paused: true));
    await rules().upsert(rule('ended', endsOn: DateTime.utc(2026, 10, 31)));
    await generator(DateTime(2026, 12, 10))();
    final all = await entriesRepo.watchAll().first;
    expect(
      all
          .where((e) => e.recurringRuleId == 'skip')
          .map((e) => e.occurredOn.month),
      unorderedEquals([10, 12]),
    );
    expect(all.where((e) => e.recurringRuleId == 'paused'), isEmpty);
    expect(
      all
          .where((e) => e.recurringRuleId == 'ended')
          .map((e) => e.occurredOn.month),
      [10],
    );
  });

  test('a deleted rule adds nothing; its entries stay', () async {
    await rules().upsert(rule('r1'));
    await generator(DateTime(2026, 11, 10))();
    await rules().softDelete('r1');
    expect(await generator(DateTime(2027, 5, 10))(), 0);
    expect(await entriesRepo.watchAll().first, hasLength(2));
  });

  test('income rules generate income', () async {
    await rules().upsert(rule('pay', kind: Kind.income, day: 1));
    await generator(DateTime(2026, 12, 3))();
    expect(await dates(), [
      '2026-10-01 income',
      '2026-11-01 income',
      '2026-12-01 income',
    ]);
  });

  test(
    'a transfer template is never generated, whatever the row says',
    () async {
      final db = getIt<AppDatabase>();
      await getIt<SyncedWriter>().upsert(
        db.recurringRules,
        const RecurringRulesCompanion(
          id: Value('t'),
          householdId: Value('h'),
          template: Value('{"kind":"transfer","amount_paise":100,"payer":"A"}'),
          dayOfMonth: Value(1),
          startsOn: Value('2026-10-01'),
        ),
        't',
      );
      expect(await generator(DateTime(2026, 12, 10))(), 0);
      expect(await entriesRepo.watchAll().first, isEmpty);
    },
  );

  test('two phones derive the same ids, so they converge', () async {
    // Two databases at once is the point of this test.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
    );
    final id = getIt<IdGenerator>();
    // Each phone has its own database, the same rule, and runs on its own.
    Future<EntriesRepository> phone() async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final writer = SyncedWriter(db);
      final rulesRepo = RecurringRepositoryImpl(db, RecurringDao(db), writer);
      final entries = EntriesRepositoryImpl(db, EntriesDao(db), writer);
      await rulesRepo.upsert(rule('r1'));
      await GenerateRecurring(
        rulesRepo,
        entries,
        id,
        Clock.fixed(DateTime(2026, 12, 10)),
      )();
      return entries;
    }

    final a = await (await phone()).watchAll().first;
    final b = await (await phone()).watchAll().first;
    expect(a.map((e) => e.id).toSet(), b.map((e) => e.id).toSet());
    expect(a, hasLength(3));
  });

  test('a failing write adds nothing at all', () async {
    await rules().upsert(rule('r1'));
    final db = getIt<AppDatabase>();
    // The third occurrence cannot be written, so none may be.
    await db.customStatement(
      'CREATE TRIGGER fail_dec BEFORE INSERT ON entries '
      "WHEN NEW.occurred_on = '2026-12-10' "
      "BEGIN SELECT RAISE(ABORT, 'no'); END",
    );
    await expectLater(generator(DateTime(2026, 12, 10))(), throwsA(anything));
    expect(await entriesRepo.watchAll().first, isEmpty);
  });
}
