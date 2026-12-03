import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/time/month_key.dart';

const double _wheelHeight = 120;

/// Two month wheels, From and To, in a bottom popup with an Export button.
/// Returns the chosen months (From may come out after To; the caller decides
/// what that means), or null if dismissed. [max] is the last month offered.
Future<(MonthKey, MonthKey)?> showKMonthRangePicker(
  BuildContext context, {
  required MonthKey initial,
  required MonthKey max,
}) {
  var from = initial;
  var to = initial;
  return showCupertinoModalPopup<(MonthKey, MonthKey)>(
    context: context,
    builder: (context) {
      Widget wheel(String label, MonthKey start, ValueChanged<MonthKey> set) =>
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: KSpace.s4),
            child: Row(
              children: [
                SizedBox(
                  width: KSize.key,
                  child: Text(
                    label,
                    style: KText.body.copyWith(
                      color: KColors.ink2.resolveFrom(context),
                    ),
                  ),
                ),
                Expanded(
                  child: SizedBox(
                    height: _wheelHeight,
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.monthYear,
                      initialDateTime: DateTime(start.year, start.month),
                      maximumDate: DateTime(max.year, max.month),
                      onDateTimeChanged: (d) => set(MonthKey(d.year, d.month)),
                    ),
                  ),
                ),
              ],
            ),
          );
      return DecoratedBox(
        decoration: BoxDecoration(color: KColors.surface.resolveFrom(context)),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  onPressed: () => Navigator.of(context).pop((from, to)),
                  minimumSize: const Size.square(KSize.tap),
                  child: Text(
                    'Export',
                    style: KText.headline.copyWith(
                      color: KColors.accent.resolveFrom(context),
                    ),
                  ),
                ),
              ),
              wheel('From', initial, (m) => from = m),
              wheel('To', initial, (m) => to = m),
            ],
          ),
        ),
      );
    },
  );
}
