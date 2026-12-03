import 'package:clock/clock.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/features/entries/data/entries_dao.dart';
import 'package:kharcha/features/entries/data/entries_repository_impl.dart';
import 'package:kharcha/features/recurring/data/recurring_dao.dart';
import 'package:kharcha/features/recurring/data/recurring_repository_impl.dart';
import 'package:kharcha/features/recurring/domain/use_cases/generate_recurring.dart';
import 'package:kharcha/features/sync/data/sync_engine.dart';
import 'package:kharcha/features/sync/data/sync_row_mapper.dart';
import 'package:kharcha/features/sync/domain/sync_gateway.dart';

/// One simulated phone: its own in-memory database, writer and engine.
class SyncDevice {
  new(SyncGateway gateway, {this.household = 'h'}) {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    writer = SyncedWriter(db);
    engine = SyncEngine(
      db,
      gateway,
      writer,
      Clock(() => wallNow),
      sleep: sleeps.record,
    );
    entries = EntriesRepositoryImpl(db, EntriesDao(db), writer);
    rules = RecurringRepositoryImpl(db, RecurringDao(db), writer);
  }

  final String household;

  /// The engine's idea of now; far ahead of the stamps tests write.
  DateTime wallNow = DateTime.utc(2027);
  final db = AppDatabase(NativeDatabase.memory());
  late final SyncedWriter writer;
  late final SyncEngine engine;
  late final EntriesRepositoryImpl entries;
  late final RecurringRepositoryImpl rules;

  /// Waits the engine asked for instead of sleeping.
  final sleeps = <Duration>[];

  Future<void> init() => db
      .into(db.localProfile)
      .insert(LocalProfileCompanion.insert(householdId: household));

  Future<void> close() => db.close();

  /// Runs [body] with the writer's clock at [t].
  Future<T> at<T>(DateTime t, Future<T> Function() body) =>
      withClock(Clock.fixed(t), body);

  /// A generator for "today is [today]".
  GenerateRecurring generator(DateTime today) =>
      GenerateRecurring(rules, entries, IdGenerator(), Clock.fixed(today));

  /// Every row of the three tables as sync JSON, by table then id.
  Future<Map<String, List<Map<String, Object?>>>> dump() async {
    final tables = <String, TableInfo<Table, Object?>>{
      'categories': db.categories,
      'recurring_rules': db.recurringRules,
      'entries': db.entries,
    };
    return {
      for (final e in tables.entries)
        e.key: [
          for (final r in await db.select(e.value).get())
            rowToJson(e.value, (r as Insertable<Object?>?)!),
        ]..sort((a, b) => (a['id']! as String).compareTo(b['id']! as String)),
    };
  }

  Future<List<OutboxRow>> outbox() => db.select(db.outbox).get();
}

extension on List<Duration> {
  Future<void> record(Duration d) async => add(d);
}
