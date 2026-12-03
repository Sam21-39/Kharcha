import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/time/date_labels.dart';

const double _pickerHeight = 216;

/// Wheel date picker in a bottom popup with a Done button. Returns the chosen
/// calendar date at UTC midnight, or null if dismissed.
Future<DateTime?> showKDatePicker(
  BuildContext context, {
  required DateTime initial,
  DateTime? max,
}) {
  var picked = dateOnly(initial);
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (context) => DecoratedBox(
      decoration: BoxDecoration(color: KColors.surface.resolveFrom(context)),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: CupertinoButton(
                onPressed: () => Navigator.of(context).pop(picked),
                minimumSize: const Size.square(KSize.tap),
                child: Text(
                  'Done',
                  style: KText.headline.copyWith(
                    color: KColors.accent.resolveFrom(context),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: _pickerHeight,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                // The wheels work in the phone's calendar; entries store the
                // date alone.
                initialDateTime: DateTime(
                  initial.year,
                  initial.month,
                  initial.day,
                ),
                maximumDate: max,
                onDateTimeChanged: (d) =>
                    picked = DateTime.utc(d.year, d.month, d.day),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
