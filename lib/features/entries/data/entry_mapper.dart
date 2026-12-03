import 'package:drift/drift.dart';
import 'package:kharcha/core/database/app_database.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/core/time/date_labels.dart';
import 'package:kharcha/features/entries/domain/entry.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';

/// Row to domain.
Entry entryFromRow(EntryRow r) => Entry(
  id: r.id,
  householdId: r.householdId,
  kind: Kind.fromDb(r.kind),
  amount: Paise(r.amountPaise),
  occurredOn: fromIsoDate(r.occurredOn),
  payer: Payer.fromDb(r.payer),
  categoryId: r.categoryId,
  incomeSource: r.incomeSource,
  payee: r.payee == null ? null : Payer.fromDb(r.payee!),
  split: Split.fromDb(r.split),
  paymentMode: r.paymentMode,
  note: r.note,
  recurringRuleId: r.recurringRuleId,
  source: EntrySource.fromDb(r.source),
  clientModifiedAt: r.clientModifiedAt,
);

/// Domain to row, undeleted. `sheet_row_key`, `server_updated_at` and
/// `modified_by` are left absent so updates keep them.
EntriesCompanion entryToCompanion(Entry e) => EntriesCompanion(
  id: Value(e.id),
  householdId: Value(e.householdId),
  kind: Value(e.kind.db),
  amountPaise: Value(e.amount.value),
  occurredOn: Value(toIsoDate(dateOnly(e.occurredOn))),
  payer: Value(e.payer.db),
  categoryId: Value(e.categoryId),
  incomeSource: Value(e.incomeSource),
  payee: Value(e.payee?.db),
  split: Value(e.split.db),
  paymentMode: Value(e.paymentMode),
  note: Value(e.note),
  recurringRuleId: Value(e.recurringRuleId),
  source: Value(e.source.db),
  deletedAt: const Value(null),
);
