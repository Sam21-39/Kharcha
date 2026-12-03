# HomeWidget

Home widget: shows Left to spend on the home screen and opens the keypad in one tap.

- Small: left this month, bar, per-day amount, + button (deep link `kharcha://add`).
- Medium: adds today's last two entries.
- Follows light/dark with the system. Data refreshes on each save and every 30 minutes (Flutter `home_widget` package + WidgetKit).
