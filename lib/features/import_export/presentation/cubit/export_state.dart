import 'package:freezed_annotation/freezed_annotation.dart';

part 'export_state.freezed.dart';

/// Where an export stands.
@freezed
sealed class ExportState with _$ExportState {
  /// Nothing running.
  const factory idle() = ExportIdle;

  /// Reading entries and writing the files.
  const factory working() = ExportWorking;

  /// The last try failed; [message] is safe to show.
  const factory error(String message) = ExportError;
}
