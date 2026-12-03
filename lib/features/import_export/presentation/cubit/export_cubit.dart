import 'dart:async';
import 'dart:ui' show Rect;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:kharcha/core/share/file_sharer.dart';
import 'package:kharcha/core/time/month_key.dart';
import 'package:kharcha/features/categories/domain/categories_repository.dart';
import 'package:kharcha/features/entries/domain/entries_repository.dart';
import 'package:kharcha/features/household/domain/payer_names.dart';
import 'package:kharcha/features/household/domain/profile_repository.dart';
import 'package:kharcha/features/import_export/domain/use_cases/export_csv.dart';
import 'package:kharcha/features/import_export/presentation/cubit/export_state.dart';

/// Exports a month range as `kharcha-expenses-<from>-<to>.csv` and
/// `kharcha-income-<from>-<to>.csv` and opens the share sheet.
@injectable
class ExportCubit extends Cubit<ExportState> {
  /// Creates the cubit.
  new(this._entries, this._categories, this._profiles, this._sharer)
    : super(const ExportState.idle());

  final EntriesRepository _entries;
  final CategoriesRepository _categories;
  final ProfileRepository _profiles;
  final FileSharer _sharer;

  /// Exports [from] to [to], both months included. A range given backwards is
  /// swapped. [origin] anchors the share sheet on iPad.
  Future<void> export(MonthKey from, MonthKey to, {Rect? origin}) async {
    if (state is ExportWorking) return;
    emit(const ExportState.working());
    try {
      final (a, b) = from.compareTo(to) <= 0 ? (from, to) : (to, from);
      final files = exportCsv(
        entries: await _entries.watchAll().first,
        cats: await _categories.watchAll(includeDeleted: true).first,
        names: PayerNames.fromProfile(await _profiles.ensureProfile()),
        from: a,
        to: b,
      );
      final range = a == b ? '$a' : '${a}_$b';
      await _sharer.share({
        'kharcha-expenses-$range.csv': files.expenses,
        'kharcha-income-$range.csv': files.income,
      }, origin: origin);
      if (!isClosed) emit(const ExportState.idle());
    } on Object {
      if (!isClosed) {
        emit(
          const ExportState.error(
            'Couldn’t export. Your entries are safe; try again.',
          ),
        );
      }
    }
  }
}
