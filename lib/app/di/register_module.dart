import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/database/key_store.dart';
import 'package:kharcha/core/database/synced_writer.dart';
import 'package:kharcha/core/ids/id_generator.dart';
import 'package:kharcha/core/logging/sync_log.dart';
import 'package:kharcha/core/share/file_sharer.dart';
import 'package:kharcha/features/categories/data/categories_dao.dart';
import 'package:kharcha/features/categories/data/categories_repository_impl.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/entries/data/entries_dao.dart';
import 'package:kharcha/features/entries/data/entries_repository_impl.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/household/data/profile_dao.dart';
import 'package:kharcha/features/household/data/profile_repository_impl.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/recurring/data/recurring_dao.dart';
import 'package:kharcha/features/recurring/data/recurring_repository_impl.dart';
import 'package:kharcha/features/recurring/domain/recurring_repository.dart';
import 'package:kharcha/features/sync/data/sync_engine.dart';
import 'package:kharcha/features/sync/data/unconfigured_sync_gateway.dart';
import 'package:kharcha/features/sync/domain/sync_gateway.dart';

/// Objects the container cannot build itself. [AppDatabase] is not here: it
/// opens asynchronously, so `bootstrap` registers it before first use.
@module
abstract class RegisterModule {
  /// System clock: the only source of "now" in the app, so tests can fake time.
  @lazySingleton
  Clock get clock => const Clock();

  /// The database key in the Keychain.
  @lazySingleton
  KeyStore get keyStore => KeyStore();

  /// Writes files and opens the share sheet.
  @lazySingleton
  FileSharer get fileSharer => const FileSharer();

  /// Entity id generator.
  @lazySingleton
  IdGenerator get ids => IdGenerator();

  /// Row plus outbox writes in one transaction.
  @lazySingleton
  SyncedWriter syncedWriter(AppDatabase db) => SyncedWriter(db);

  /// Entries.
  @lazySingleton
  EntriesRepository entriesRepository(AppDatabase db, SyncedWriter writer) =>
      EntriesRepositoryImpl(db, EntriesDao(db), writer);

  /// Categories.
  @lazySingleton
  CategoriesRepository categoriesRepository(
    AppDatabase db,
    SyncedWriter writer,
  ) => CategoriesRepositoryImpl(db, CategoriesDao(db), writer);

  /// Recurring rules.
  @lazySingleton
  RecurringRepository recurringRepository(
    AppDatabase db,
    SyncedWriter writer,
  ) => RecurringRepositoryImpl(db, RecurringDao(db), writer);

  /// The local profile.
  @lazySingleton
  ProfileRepository profileRepository(AppDatabase db, IdGenerator ids) =>
      ProfileRepositoryImpl(ProfileDao(db), ids);

  /// The server side of sync.
  // ponytail: M3-T11 swaps in SupabaseSyncGateway once sign-in exists.
  @lazySingleton
  SyncGateway get syncGateway => const UnconfiguredSyncGateway();

  /// Push and pull.
  @lazySingleton
  SyncEngine syncEngine(
    AppDatabase db,
    SyncGateway gateway,
    SyncedWriter writer,
    Clock clock,
  ) => SyncEngine(db, gateway, writer, clock);

  /// The `sync_log` ring buffer.
  @lazySingleton
  SyncLogger syncLogger(AppDatabase db, Clock clock) => SyncLogger(db, clock);
}
