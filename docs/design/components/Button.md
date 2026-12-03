# Button

Buttons: one ink-filled primary per screen, accent only for the save action on the keypad sheet.

| Variant | Class | Use |
|---|---|---|
| Primary | `k-btn--primary` | The main action on onboarding and sheets (`ink` fill, `on-ink` text). |
| Accent | `k-btn--accent` | Save on the add-expense sheet. The only accent-filled button in the app. |
| Secondary | `k-btn--secondary` | Second actions: Import CSV, Export, Skip. `surface-2` fill. |
| Plain | `k-btn--plain` | Nav bar actions and Cancel. Accent text, no fill. |
| Destructive | `k-btn--destructive` | Delete inside detail screens; always followed by a confirm alert. |

- Height 50px, capsule (`radius-pill`, the iOS 26/27 button shape), label in `headline` (17/22 semibold). Full width (`k-btn--block`) inside sheets and onboarding.
- Disabled: `surface-2` fill with `ink-3` text, and the label says what is happening ("Saving…").
- Flutter: `CupertinoButton.filled` with `color: ink`; plain = `CupertinoButton` with no padding.
