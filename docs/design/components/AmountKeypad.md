# AmountKeypad

Amount keypad: the add-expense sheet, built so an entry takes about three taps.

Flow: type amount → tap a category chip → Save. Date (today), payer (this phone's owner) and payment mode (last used) are pre-filled and changeable via the hint line and the calendar button.

- Amount in `amount-hero`, the ₹ in `ink-2`. Indian grouping updates as you type.
- Keys: 60px tall, `surface-2`, `radius-sm`; `00` and delete have no fill. Haptic selection tick on each key.
- Save is the accent button and repeats the amount. Disabled until amount > 0 and a category is chosen.
- Optional note field appears on tap of the hint line, above the keypad.
