# Alert

Alert: the iOS centred dialog, only for decisions that are hard to reverse.

- Title says the question; message names exactly what is affected (amount, date, count).
- iOS 27 style: `radius-xl` card, left-aligned title and message, two capsule buttons side by side; safe choice on `surface-2` left, destructive filled `negative` right.
- Use for: delete entry, delete category with entries, replace data on import, sign out and remove local data. Never for success messages (use a toast).
