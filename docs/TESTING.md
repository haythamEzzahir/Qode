# Testing

## 1. Strategy

| Level | Tool | Scope | Owner |
|---|---|---|---|
| Unit | `flutter_test` | models, services, providers, backend helpers | Author of the code |
| Widget | `flutter_test` | form validation, unanswered submit block, list updates, empty states | Screen owners + Dev 5 |
| Manual | emulator or phone | full scenario | Dev 5 + all |

Rules:

- Tests are written with the code, in the same PR.
- Services are tested without any Flutter widget.
- Use seeded `Random` for quiz code generation tests.
- Use `MockClient` (`package:http/testing.dart`) for `AiQuizService` tests; use `InMemoryAuthStorage` for `AuthProvider` tests; use a fake `AiQuizService` for `AiQuizProvider` tests.
- Test names describe behavior: `blocks submission when a question is unanswered`.
- AI and demo questions are written with AI assistance, then verified by a teammate (BR-19).

## 2. Commands

```bash
flutter test                                   # all Flutter tests
flutter test test/services                     # one folder
flutter test test/services/scoring_service_test.dart
flutter analyze
dart format --output=none --set-exit-if-changed .
```

Backend (`backend/` is a separate Dart package):

```bash
cd backend
dart pub get
dart test
dart analyze
```

## 3. Required validation tests → automated tests

These are the tests named in the “Done when” section of the cahier des charges:

| Required test | Automated test | Rule |
|---|---|---|
| Each question has 4 options and 1 correct answer | `QuestionValidator` tests (each constraint: option count, duplicate options, blank fields, `correctIndex` null/out of range) + seed integrity test (`demo_dataset`) + `AiQuizService` rejection of invalid AI questions | BR-01, BR-02 |
| A question without an answer blocks final validation | `QuizSessionProvider`: `canSubmit` false and `submit()` throws while a question is unanswered, `unansweredNumbers` correct; widget test on `PlayScreen` | BR-04 |
| The score matches the answers | `ScoringService` tests including 4 of 5 → `4/5`, `80 %`, all wrong, all right, null answer = 0; `QuizSessionProvider.submit` uses the service | BR-03, BR-06 |
| Editing a question does not change an old result | Provider test: submit an attempt, then `updateQuestion` and `removeQuestion` the question; `attempt.questions` and `attempt.answers` are unchanged; correction still shows the old content | BR-05 |
| Empty lists show an empty state | Widget tests: empty Home (no quiz), empty Your Quizzes, empty History, empty filtered History, empty Manage questions, empty AI saved quizzes | BR-07 |
| Form errors are shown | Widget/provider tests: blank fields, duplicate options, missing correct answer, blank quiz title, register errors (blank, bad email, short password, mismatch) | BR-07, BR-09, BR-11 |

Additional mandatory tests:

- `QuizCodeGenerator`: length 6, only alphabet chars, normalized lookup (BR-10).
- `QuizCatalogProvider.addQuiz`: unique code even when the generator repeats, validation errors, language canonicalization.
- `QuizCatalogProvider.addQuestion` / `updateQuestion`: trims strings, reuses existing language spelling, unknown ids throw `StateError`, `notifyListeners` called.
- `AuthProvider`: onboarding flag persisted, register auto-login, duplicate email rejected, login wrong password → generic error, logout keeps accounts.
- `HistoryProvider`: newest first, duplicate id ignored, average/best percent null when empty.
- `AiQuizService`: request body/headers, timeout/network/HTTP error mapping, invalid JSON, wrong count, invalid question rejected, conversion sets `source = ai`.
- `AiQuizProvider`: cannot generate without language/level, cancel discards in-flight result, error message set on failure.
- Backend: request validation (400), 4-option check and retry, 502 on invalid AI output, key never returned in responses.
- `QuizSessionProvider`: double submit throws and creates one attempt; `reset` clears; `progress` values; snapshot survives catalog edit.

## 4. Manual scenario (full MVP)

Run on a clean app start on an Android phone or emulator. Tick each step.

- [ ] First launch: Splash → Onboarding (3 pages) → Login
- [ ] Register with blank fields: errors shown, nothing saved
- [ ] Register with mismatching passwords: error shown
- [ ] Register valid account: lands on Home with greeting
- [ ] Restart app: onboarding skipped, still logged in
- [ ] Home shows featured quiz; Your Quizzes lists demo quizzes; bottom bar Home / Quizzes / Leaderboard / + works
- [ ] Logout: returns to Login; back does not reopen Home
- [ ] Login with wrong password: error, still on Login
- [ ] Login with valid account: Home
- [ ] Choose Dart / Débutant quiz (5 questions); start; Play shows “Question 1/5” and progress
- [ ] Change an answer: the new choice replaces the old one; Previous/Next works
- [ ] Try to submit with one question unanswered: blocked, missing question number shown
- [ ] Answer everything and submit: Result shows `x/5`, percent and the not-a-certification notice
- [ ] Open Correction: each question shows chosen answer, correct answer and explanation
- [ ] Open History: attempt listed first with date, language, level, score; filter by language; indicators correct
- [ ] Enter a demo code (e.g. `dart26` lowercase/with spaces): Quiz found shows preview; Start Now plays it
- [ ] Enter an unknown code: error/empty state, no crash
- [ ] Create quiz: blank title shows errors; valid title creates quiz and shows auto-generated 6-char code
- [ ] Add question: blank field and duplicate options show errors; valid question saved; last question “Terminer” opens Share
- [ ] Share: Copy code works, invite link shown, phone share sheet opens
- [ ] Your Quizzes: new quiz appears; open Manage questions: add, edit, delete (confirmation asked); home counts update
- [ ] Re-open the earlier correction/result: old attempt is unchanged after edit/delete (BR-05)
- [ ] Delete questions until a quiz has none: cannot start, message shown
- [ ] Leave a quiz in progress: confirmation asked
- [ ] AI quiz: choose Dart, Débutant, 5 questions → Generating → quiz opens in Play; AI questions carry “Generated by AI – verify” in correction
- [ ] AI quiz with backend stopped: clear error, demo dataset still usable
- [ ] AI generating: Cancel returns to selection, no quiz saved
- [ ] History and Your Quizzes empty states (fresh install with cleared data if needed), filtered history empty with “clear filter”
- [ ] Leaderboard (if built): Weekly / All Time tabs, podium top 3, list renders

## 5. Bug reports

One GitHub issue per bug with label `bug`: steps, expected result, actual result, screenshot, related rule ID, file owner.
