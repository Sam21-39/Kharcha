import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/result/failure.dart';
import 'package:kharcha/core/result/result.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/entries/data/entries_dao.dart';
import 'package:kharcha/features/entries/data/entries_repository_impl.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/recurring/domain/recurring_rule.dart';

Entry entry(
  String id, {
  int rupees = 100,
  DateTime? on,
  String? note,
  Kind kind = Kind.expense,
}) => Entry(
  id: id,
  householdId: 'h',
  kind: kind,
  amount: Paise.fromRupees(rupees),
  occurredOn: on ?? DateTime.utc(2026, 12, 3),
  payer: Payer.a,
  note: note,
);

void main() {
  late AppDatabase db;
  late EntriesRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = EntriesRepositoryImpl(db, EntriesDao(db), SyncedWriter(db));
  });
  tearDown(() => db.close());

  const dec = MonthKey(2026, 12);

  test('create, round trip, outbox row', () async {
    await repo.create(
      entry(
        'e1',
        rupees: 1450,
        note: 'Swiggy',
      ).copyWith(categoryId: 'c1', paymentMode: 'UPI', payee: Payer.b),
    );
    final got = (await repo.watchMonth(dec).first).single;
    expect(got.amount, Paise.fromRupees(1450));
    expect(got.occurredOn, DateTime.utc(2026, 12, 3));
    expect(
      (got.note, got.categoryId, got.paymentMode),
      ('Swiggy', 'c1', 'UPI'),
    );
    expect(got.payee, Payer.b);
    expect(got.clientModifiedAt, isNotNull);
    expect(await db.select(db.outbox).get(), hasLength(1));
  });

  test(
    'watchMonth re-emits on write, bounded to the month, newest first',
    () async {
      final emissions = <List<String>>[];
      final sub = repo
          .watchMonth(dec)
          .listen((l) => emissions.add(l.map((e) => e.id).toList()));
      await pumpEventQueue();
      await repo.create(entry('a', on: DateTime.utc(2026, 12)));
      await pumpEventQueue();
      await repo.create(entry('b', on: DateTime.utc(2026, 12, 31)));
      await repo.create(entry('nov', on: DateTime.utc(2026, 11, 30)));
      await repo.create(entry('jan', on: DateTime.utc(2027)));
      await pumpEventQueue();
      await sub.cancel();
      expect(emissions.first, isEmpty);
      expect(emissions.any((l) => l.length == 1 && l.first == 'a'), isTrue);
      expect(emissions.last, ['b', 'a']);
    },
  );

  test('update changes the row, including clearing a field', () async {
    await repo.create(entry('e1', note: 'old'));
    await repo.update(entry('e1', rupees: 250));
    final got = (await repo.watchMonth(dec).first).single;
    expect(got.amount, Paise.fromRupees(250));
    expect(got.note, isNull);
    expect(await db.select(db.entries).get(), hasLength(1));
    expect(await db.select(db.outbox).get(), hasLength(2));
  });

  test('update keeps columns the domain does not carry', () async {
    await repo.create(entry('e1'));
    await (db.update(db.entries)..where((e) => e.id.equals('e1'))).write(
      const EntriesCompanion(sheetRowKey: Value('k1')),
    );
    await repo.update(entry('e1', rupees: 5));
    final row = await db.select(db.entries).getSingle();
    expect(row.sheetRowKey, 'k1');
  });

  test(
    'soft delete excludes from every stream; restore brings it back',
    () async {
      await repo.create(entry('e1', note: 'Swiggy'));
      await repo.create(entry('e2'));
      await repo.softDelete('e1');

      expect((await repo.watchMonth(dec).first).map((e) => e.id), ['e2']);
      expect(
        await repo.watchDay(DateTime.utc(2026, 12, 3)).first,
        hasLength(1),
      );
      expect(await repo.watchById('e1').first, isNull);
      expect(await repo.search('swiggy').first, isEmpty);
      expect(await db.select(db.entries).get(), hasLength(2));

      await repo.restore('e1');
      expect((await repo.watchMonth(dec).first).map((e) => e.id).toSet(), {
        'e1',
        'e2',
      });
      expect((await repo.watchById('e1').first)?.note, 'Swiggy');
      expect(await db.select(db.outbox).get(), hasLength(4));
    },
  );

  test('watchById re-emits on edit and on delete', () async {
    await repo.create(entry('e1', rupees: 10));
    final amounts = <int?>[];
    final sub = repo
        .watchById('e1')
        .listen((e) => amounts.add(e?.amount.value));
    await pumpEventQueue();
    await repo.update(entry('e1', rupees: 20));
    await pumpEventQueue();
    await repo.softDelete('e1');
    await pumpEventQueue();
    await sub.cancel();
    expect(amounts, [1000, 2000, null]);
  });

  test('restore of a missing id does nothing', () async {
    await repo.restore('nope');
    expect(await db.select(db.outbox).get(), isEmpty);
  });

  test('watchDay returns that calendar day only', () async {
    await repo.create(entry('a', on: DateTime.utc(2026, 12, 3)));
    await repo.create(entry('b', on: DateTime.utc(2026, 12, 4)));
    final day = await repo.watchDay(DateTime(2026, 12, 3, 23, 59)).first;
    expect(day.map((e) => e.id), ['a']);
  });

  test('search by note (any case, wildcards literal) and by amount', () async {
    await repo.create(entry('a', rupees: 850, note: 'Swiggy dinner'));
    await repo.create(entry('b', rupees: 200, note: '100% milk'));
    await repo.create(entry('c', rupees: 300));
    Future<List<String>> ids(String q) async =>
        (await repo.search(q).first).map((e) => e.id).toList();

    expect(await ids('swiggy'), ['a']);
    expect(await ids('DINNER'), ['a']);
    expect(await ids('850'), ['a']);
    expect(await ids('₹850'), ['a']);
    expect(await ids('100%'), ['b']);
    expect(await ids('%'), ['b']);
    expect(await ids('_'), isEmpty);
    expect(await ids('zzz'), isEmpty);
  });

  test(
    'update of a missing or deleted entry is NotFound and writes nothing',
    () async {
      final missing = await repo.update(entry('nope'));
      expect(missing, isA<Err<void>>());
      expect((missing as Err<void>).failure, isA<NotFoundFailure>());
      expect(await db.select(db.entries).get(), isEmpty);

      await repo.create(entry('e1', note: 'old'));
      await repo.softDelete('e1');
      final outboxBefore = await db.select(db.outbox).get();
      final deleted = await repo.update(entry('e1', note: 'new'));
      expect(deleted, isA<Err<void>>());
      final row = await db.select(db.entries).getSingle();
      expect((row.note, row.deletedAt != null), ('old', true));
      expect(await db.select(db.outbox).get(), hasLength(outboxBefore.length));

      await repo.restore('e1');
      expect(await repo.update(entry('e1', note: 'new')), isA<Ok<void>>());
      expect((await repo.watchById('e1').first)?.note, 'new');
    },
  );

  test('blank or whitespace search finds nothing', () async {
    await repo.create(entry('a', note: 'Swiggy'));
    await repo.create(entry('b', rupees: 5));
    for (final q in ['', ' ', '  \t']) {
      expect(await repo.search(q).first, isEmpty, reason: q);
    }
  });

  test('occurredOn keeps its calendar day whatever time it carries', () async {
    final utcNow = DateTime.utc(2026, 12, 3, 21, 30);
    final phoneDay = utcNow.toLocal();
    await repo.create(entry('a', on: DateTime(2026, 12, 5, 23, 59)));
    await repo.create(entry('b', on: utcNow));
    final rows = {
      for (final r in await db.select(db.entries).get()) r.id: r.occurredOn,
    };
    expect(rows['a'], '2026-12-05');
    expect(rows['b'], '2026-12-${phoneDay.day.toString().padLeft(2, '0')}');
    final got = (await repo.watchById('a').first)!;
    expect(got.occurredOn, DateTime.utc(2026, 12, 5));
  });

  test('month range query uses the occurred_on index', () async {
    final plan = await db
        .customSelect(
          'EXPLAIN QUERY PLAN SELECT * FROM entries '
          "WHERE deleted_at IS NULL AND occurred_on >= '2026-12-01' "
          "AND occurred_on < '2027-01-01' "
          'ORDER BY occurred_on DESC, id DESC',
        )
        .get();
    final detail = plan.map((r) => r.read<String>('detail')).join(' ');
    expect(detail, contains('entries_occurred_on'));
    expect(detail, isNot(contains('SCAN entries')));
  });

  group('createWithRule', () {
    RecurringRule rule() => RecurringRule(
      id: 'r',
      householdId: 'h',
      template: RecurringTemplate(
        kind: Kind.expense,
        amount: Paise.fromRupees(100),
        payer: Payer.a,
      ),
      dayOfMonth: 3,
      startsOn: DateTime.utc(2027),
    );

    test('writes both', () async {
      await repo.createWithRule(
        entry('a').copyWith(recurringRuleId: 'r'),
        rule(),
      );
      expect(await db.select(db.recurringRules).get(), hasLength(1));
      expect(await repo.watchAll().first, hasLength(1));
    });

    test('a failing entry rolls the rule back, outbox too', () async {
      // A note over 200 characters breaks the table check, after the rule.
      final bad = entry('a', note: 'x' * 201).copyWith(recurringRuleId: 'r');
      await expectLater(repo.createWithRule(bad, rule()), throwsA(anything));
      expect(await db.select(db.recurringRules).get(), isEmpty);
      expect(await db.select(db.entries).get(), isEmpty);
      expect(await db.select(db.outbox).get(), isEmpty);
    });
  });

  test('exists sees deleted rows, not missing ones', () async {
    await repo.create(entry('a'));
    await repo.softDelete('a');
    expect(await repo.exists('a'), isTrue);
    expect(await repo.exists('b'), isFalse);
  });
}
