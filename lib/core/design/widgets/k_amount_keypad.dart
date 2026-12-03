import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';

const List<List<String?>> _rows = [
  ['1', '2', '3'],
  ['4', '5', '6'],
  ['7', '8', '9'],
  ['00', '0', null],
];

/// 3 by 4 number pad. `00` and delete have no fill. Each key ticks.
class KAmountKeypad extends StatelessWidget {
  /// Creates the keypad.
  const new({required this.onDigit, required this.onDelete, super.key});

  /// Called with "0" to "9" or "00".
  final ValueChanged<String> onDigit;

  /// Called when delete is tapped.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    // Keys are fixed-height: follow Dynamic Type up to 1.3x, then stop so the
    // keypad never outgrows the sheet.
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(maxScaleFactor: 1.3),
      ),
      child: Column(
        spacing: KSpace.s2,
        children: [
          for (final row in _rows)
            Row(
              spacing: KSpace.s2,
              children: [
                for (final key in row)
                  Expanded(
                    child: _Key(
                      label: key,
                      filled: key != '00' && key != null,
                      onTap: () {
                        unawaited(HapticFeedback.selectionClick());
                        if (key == null) {
                          onDelete();
                        } else {
                          onDigit(key);
                        }
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const new({required this.label, required this.filled, required this.onTap});

  /// Null is the delete key.
  final String? label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label ?? 'Delete digit',
      excludeSemantics: true,
      onTap: onTap,
      child: CupertinoButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        minimumSize: const Size.fromHeight(KSize.key),
        color: filled ? KColors.surface2.resolveFrom(context) : null,
        borderRadius: BorderRadius.circular(KRadius.sm),
        pressedOpacity: 0.6,
        child: label == null
            ? const KIcon(KIcons.backspace)
            : Text(
                label!,
                style: KText.title1.copyWith(
                  fontWeight: FontWeight.w400,
                  color: KColors.ink.resolveFrom(context),
                ),
              ),
      ),
    );
  }
}
