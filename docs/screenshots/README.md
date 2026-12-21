# Demo screenshots (T-43)

Delivery requires real screenshots from an Android phone or emulator (or an iOS simulator). This folder is owned by Dev 5. Do **not** add rendered widget tests or edited images as substitutes: the screenshots must show the running app on a target device.

## Required files

| File | Screen | Notes |
|---|---|---|
| `01-quiz-list.png` | Your Quizzes (`/your-quizzes`) | Show at least two quiz cards and the bottom bar |
| `02-question-form.png` | Question form (`/questions/form`) | Show the four option fields and the validation state |
| `03-result.png` | Result (`/result`) | Show `4/5`, `80 %` and the not-a-certification notice |

Optional, if time allows: `04-leaderboard.png` (Weekly / All Time) and `05-ai-quiz.png` (AI label).

## Capture procedure

1. Start from a clean app install so the demo dataset is intact.
2. Run on a real Android phone/emulator or iOS simulator: `flutter run --release`.
3. Use the device's native resolution; hide the keyboard and any debug banner.
4. Keep the UI in French and capture the whole device screen, not a cropped widget.
5. Save the PNGs with the exact names above in this folder.
6. Confirm each screenshot matches the current `develop` build before the demo.

## Status

| Item | Status | Owner |
|---|---|---|
| Android/iOS device available on this machine | Pending - no emulator installed | Dev 5 |
| `01-quiz-list.png` | Pending | Dev 5 |
| `02-question-form.png` | Pending | Dev 5 |
| `03-result.png` | Pending | Dev 5 |
| Optional leaderboard / AI screenshots | Pending | Dev 5 |

These are intentionally unchecked: the development machine only exposes Windows desktop and browsers, which are not target platforms and cannot satisfy T-43.
