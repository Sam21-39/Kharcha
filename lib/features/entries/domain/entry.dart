import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kharcha/core/money/paise.dart';
import 'package:kharcha/features/entries/domain/entry_source.dart';
import 'package:kharcha/features/entries/domain/kind.dart';
import 'package:kharcha/features/entries/domain/payer.dart';
import 'package:kharcha/features/entries/domain/split.dart';

part 'entry.freezed.dart';

/// One expense, income or settle-up transfer.
@freezed
abstract class Entry with _$Entry {
  /// Creates an entry. [occurredOn] is a calendar date at UTC midnight.
  const factory({
    required String id,
    required String householdId,
    required Kind kind,
    required Paise amount,
    required DateTime occurredOn,
    required Payer payer,
    String? categoryId,
    String? incomeSource,
    Payer? payee,
    @Default(Split.both) Split split,
    String? paymentMode,
    String? note,
    String? recurringRuleId,
    @Default(EntrySource.app) EntrySource source,
    DateTime? clientModifiedAt,
  }) = _Entry;
}
