# Tasks and Work Split

5 developers, 1 week, with AI assistance. Ownership is by files, so pull requests rarely conflict. One task = one issue = one PR targeting `develop`.

## 1. Roles

| Dev | Screens | Main tasks | Owns |
|---|---|---|---|
| **Dev 1 (lead)** | 7 Home, 8 Your Quizzes | Project setup, theme and colors from Figma, shared widgets, bottom bar, models, providers, demo dataset, score class and its tests, README, integration | `lib/models/`, `lib/core/`, `lib/main.dart`, `lib/data/demo_dataset.dart`, `lib/services/scoring_service.dart`, `question_validator.dart`, `quiz_code_generator.dart`, `lib/providers/quiz_catalog_provider.dart`, `lib/screens/home_screen.dart`, `lib/screens/your_quizzes_screen.dart`, `lib/widgets/empty_state.dart`, `qode_button.dart`, `qode_bottom_bar.dart`, `quiz_card.dart`, `README.md`, `docs/`, `.github/` |
| **Dev 2** | 1–4 Splash and onboarding, 5 Login, 6 Register, N4 Result, N5 Correction, N6 History | Local account and session, logout, result and correction from the saved copy, history list | `lib/services/auth_storage.dart`, `lib/providers/auth_provider.dart`, `lib/providers/history_provider.dart`, `lib/screens/splash_screen.dart`, `onboarding_screen.dart`, `login_screen.dart`, `register_screen.dart`, `result_screen.dart`, `correction_screen.dart`, `history_screen.dart`, `lib/widgets/score_summary.dart`, `review_item.dart`, `attempt_tile.dart` |
| **Dev 3** | 9 Enter code, 10 Quiz found, 14 Play, N1 N2 N3 AI quiz screens | Join by code, question screen with progress and the unanswered rule, language and level choice, generation flow | `lib/providers/quiz_session_provider.dart`, `lib/providers/ai_quiz_provider.dart`, `lib/screens/enter_code_screen.dart`, `quiz_found_screen.dart`, `play_screen.dart`, `ai_language_screen.dart`, `ai_level_screen.dart`, `ai_generating_screen.dart`, `lib/widgets/option_tile.dart`, `quiz_progress_bar.dart`, `language_option_card.dart`, `level_chip.dart` |
| **Dev 4** | 11 12 Create quiz, 13 Share, N7 Manage questions, N8 Question form | Create flow, code generation (through the catalog provider), share menu, add / edit / delete questions with validation | `lib/screens/create_quiz_details_screen.dart`, `create_quiz_question_screen.dart`, `share_quiz_screen.dart`, `manage_questions_screen.dart`, `question_form_screen.dart`, `lib/widgets/question_tile.dart`, `confirm_dialog.dart` |
| **Dev 5** | 15 Leaderboard | Leaderboard with demo data, AI generation backend (prompt, 4-option check, conversion to Question), tests, demo script, screenshots | `lib/screens/leaderboard_screen.dart`, `lib/widgets/leaderboard_row.dart`, `lib/widgets/podium.dart`, `lib/data/demo_leaderboard.dart`, `lib/services/ai_quiz_service.dart`, `backend/`, `docs/DEMO.md`, `docs/screenshots/`, tests for the above |

Tests live next to their owner's code (`test/` mirrors `lib/`). Team rule: **shared files (theme, models, providers, router) change only through Dev 1**; other developers request changes through an issue or PR comment.

## 2. Planning (1 week, with AI)

| Day | Goal | Everyone |
|---|---|---|
| 1 | Foundations | Dev 1 pushes the base by midday: project, theme from Figma, models, providers, routes, bottom bar, demo dataset, stubs of every contract signature. The others read their Figma screens and start them in their own folders |
| 2 | All screens with fake data | Each dev finishes the UI of their screens (Figma screens and new screens), with fake data kept in a separate file |
| 3 | Connect to the data | Create quiz, play, score class, attempts saved with their copy of the questions |
| 4 | Rules and AI | Result, correction, history, manage questions with form validation; AI generation endpoint and its screens |
| 5 | Integration and feature freeze | Merge everything into `develop`, run the full scenario on a phone, fix what breaks. Leaderboard only if the scenario already works (tag `v0.5.0`) |
| 6 | Quality | Empty states, form errors, unit tests, README, screenshots. Bug fixes only |
| 7 | Demo | Rehearse the 5 to 7 minute demo twice, build the APK, fix only critical bugs, merge `develop` → `main` (tag `v1.0.0`) |

Milestones on GitHub match the days: `Day 1 Foundations`, `Day 2 UI`, `Day 3 Data`, `Day 4 Rules and AI`, `Day 5 Integration`, `Day 6 Quality`, `Day 7 Demo`.

## 3. Task list

Task ID = issue title, created from `.github/ISSUE_TEMPLATE/task.md`.

### Dev 1 — foundations, catalog, Home, Your Quizzes

| ID | Day | Task | Acceptance criteria |
|---|---|---|---|
| T-01 | 1 | Repo setup with `flutter create`, add dependencies (`provider`, `shared_preferences`, `share_plus`, `http`), folders, CI, labels, milestones, branch protection, invite members | Clean clone runs `flutter pub get`, `flutter analyze`, `flutter test`; CI green |
| T-02 | 1 | Models and enums (`Level`, `ContentSource`, `Question`, `QuestionDraft`, `QuestionField`, `Quiz`, `QuizAttempt`, `UserAccount`, `LeaderboardEntry`, `LeaderboardPeriod`) | Match `CONTRACTS.md` section 1; unit tests for `QuizAttempt.percent`, `questionIds`, `toJson`/`fromJson`, unmodifiable lists |
| T-03 | 1 | `ScoringService`, `QuestionValidator`, `QuizCodeGenerator` + tests | BR-01, BR-02, BR-03, BR-06, BR-10; includes 4/5 = 80 %, all wrong, all right, empty list, seeded `Random` for codes, one test per field constraint |
| T-04 | 1 | Demo dataset (`demo_dataset.dart`) + seed integrity test | BR-19; Dart/Débutant ≥ 5 questions (code `DART26`), Python/Débutant, JavaScript/Intermédiaire, Java/Débutant ≥ 5 each; every seed question passes `isValid`, ids and codes unique |
| T-05 | 1 | Theme from Figma (`AppTheme`), routes (`AppRoutes`, `QuestionFormArgs`), `main.dart` `MultiProvider`, all contract stubs so the app starts | All routes open; no exception at startup; signatures match `CONTRACTS.md` |
| T-06 | 2 | `EmptyState`, `QodeButton`, `QodeBottomBar`, `showCreateQuizSheet`, `QuizCard` | Match contracts; used by others; `const` where possible |
| T-07 | 2–3 | `QuizCatalogProvider` + tests | `addQuiz` validation/code uniqueness, `addQuestion`/`updateQuestion`/`removeQuestion`, canonical language, unmodifiable lists, `notifyListeners`, `questionsOfQuiz` order, `addAiQuiz` |
| T-08 | 3 | `HomeScreen` and `YourQuizzesScreen` | Greeting, featured quiz, Your Quizzes with Result button, quiz code button, AI entry, logout, bottom bar; BR-07, BR-15; `GridView.builder` / `ListView.builder` |
| T-09 | 1–7 | README, docs kit, `CODEOWNERS`, CI, track PRs, review shared file changes | Docs match contracts; no PR waits more than 24 h |

### Dev 2 — account, Session, Result, Correction, History

| ID | Day | Task | Acceptance criteria |
|---|---|---|---|
| T-10 | 2 | `AuthStorage` + `AuthProvider` + tests | Local account and session persisted; onboarding flag; register/login/logout; validation errors per `BUSINESS_RULES.md` 2.3; storage failure handled; `InMemoryAuthStorage` in tests |
| T-11 | 1–2 | `SplashScreen` + `OnboardingScreen` (3 pages, frames 2–4) | Splash routes by onboarding/session state after `initialize`; onboarding completes first time only; back cannot return to onboarding |
| T-12 | 2 | `LoginScreen` + `RegisterScreen` | Field-level errors from provider, loading state, navigation to register/home; BR-09 |
| T-13 | 2–3 | `HistoryProvider` + tests | Newest first, `averagePercent`, `bestPercent`, `languages`, `filter`, duplicate id ignored, `notifyListeners` |
| T-14 | 3 | `ScoreSummary` + `ResultScreen` | Shows `x/N`, percent rounded, message, not-a-certification notice (BR-08); buttons correction, history, home; unknown `attemptId` error state |
| T-15 | 3 | `ReviewItem` + `CorrectionScreen` | `ListView.builder`; per question: statement, chosen answer, correct answer, explanation; AI notice on AI questions; unknown id handled |
| T-16 | 3 | `AttemptTile` + `HistoryScreen` | Language filter, indicators (count, average, best), empty states (no attempts, filter empty with clear action), tap opens correction; date/language/level/score |

### Dev 3 — join by code, Play, AI quiz screens

| ID | Day | Task | Acceptance criteria |
|---|---|---|---|
| T-20 | 2–3 | `QuizSessionProvider` + tests | BR-04, BR-05, BR-14; unanswered blocks submit; snapshot survives catalog edit; free navigation; `submit` builds attempt with score; one submit per session; reset |
| T-21 | 2–3 | `EnterCodeScreen` + `QuizFoundScreen` (frames 9–10) | Code trimmed/upper-cased; invalid/empty code error; unknown code empty state; found quiz preview with level, language, question count; “Start Now” starts session and opens `/play` |
| T-22 | 2–3 | `OptionTile`, `QuizProgressBar`, `PlayScreen` | One question at a time, progress “Question n/N”, option selection/replacement, previous/next, unanswered numbers message on submit attempt (BR-04); exit confirmation resets session |
| T-23 | 3 | Submit flow | `submit()` → `history.add(attempt)` once → `pushReplacementNamed('/result', attemptId)`; double tap creates one attempt |
| T-24 | 3–4 | `AiQuizProvider` + tests | Count options 5/10/15/20, `canGenerate`, success/error states, cancel/reset token discards stale results, French error message; uses a fake `AiQuizService` in tests |
| T-25 | 2–4 | `LanguageOptionCard`, `LevelChip`, `AiLanguageScreen`, `AiLevelScreen` (N1, N2) | Language grid, level chips, count selector, saved AI quizzes list (empty state), Generate button enabled/disabled, loading navigates to `/ai/generating` |
| T-26 | 4 | `AiGeneratingScreen` (N3) | Loading animation, Cancel (calls `cancel` and pops), error state with Retry/Back, success → `catalog.addAiQuiz` → `session.start` → `/play` |

### Dev 4 — create, share, manage questions

| ID | Day | Task | Acceptance criteria |
|---|---|---|---|
| T-30 | 2–3 | `CreateQuizDetailsScreen` (frame 11) | Title, language, level fields with errors from provider; auto-generated code via `catalog.addQuiz`; navigates to `/create/question` with quizId |
| T-31 | 2–3 | `CreateQuizQuestionScreen` (frame 12 + last-question state) | Statement, 4 options, correct option selector, explanation, language, level; field-level errors from `addQuestion`; question counter; next/previous question; finish → `/share` |
| T-32 | 2–4 | `ShareQuizScreen` (frame 13) | Shows code with Copy, invite link `https://qode.app/q/<code>`, phone share via `share_plus`; feedback on copy/share; back to home |
| T-33 | 2 | `QuestionTile` + `confirmDialog` | Match contracts; deletion always asks confirmation |
| T-34 | 2–4 | `ManageQuestionsScreen` (N7) | Lists the quiz's questions (statement, level, language, AI label), add button, edit, delete with confirmation, empty state with add action; refreshes after changes (BR-16) |
| T-35 | 2–4 | `QuestionFormScreen` (N8) | Add and edit modes (source preserved on edit), 4 option fields + correct selector, explanation, language, level; field-level errors (blank, duplicate options, missing correct answer); pop `true` on save |

### Dev 5 — Leaderboard, AI backend, tests, demo

| ID | Day | Task | Acceptance criteria |
|---|---|---|---|
| T-40 | 4 | `backend/` HTTP server `POST /api/generate` | `CONTRACTS.md` section 4; prompt asks French programming questions for language/level; 4-option + 1-correct check; retry once; JSON errors; key only from `AI_API_KEY` env; tests with a mocked AI client; `backend/README.md` |
| T-41 | 3–4 | `AiQuizService` + tests | Request/response contract; `Question.fromJson` conversion (`source = ai`); rejects wrong count/invalid question/HTTP error/timeout; French `AiQuizException`; tests with `MockClient` |
| T-42 | 5 | `LeaderboardScreen` + `Podium` + `LeaderboardRow` + `demo_leaderboard.dart` (frame 15) | Weekly / All Time tabs, top-3 podium and full list from static data, empty/less-than-3-safe Podium; **built last and only if the full scenario works** (BR-17) |
| T-43 | 5–7 | QA on a real phone/emulator, demo script, screenshots | Full scenario in `TESTING.md` passes; two demo rehearsals timed 5–7 min; screenshots (list, form, result) in `docs/screenshots/` |
| T-44 | 6–7 | `docs/DEMO.md` delivery checklist up to date, AI questions verified by a second teammate | Checklist complete; no AI question presented as a certification (BR-08) |

### Integration tasks (shared)

| ID | Day | Owner | Task |
|---|---|---|---|
| T-50 | 5 | Dev 1 | Merge all branches into `develop`, run the full scenario on a phone, open one issue per bug, feature freeze (tag `v0.5.0`) |
| T-51 | 6 | All | Fix bugs in own files; empty states, form errors, unit tests, README, screenshots; bug fixes only |
| T-52 | 7 | Dev 1 + all | Demo rehearsal ×2, build APK, fix only critical bugs, merge `develop` → `main`, tag `v1.0.0`, verify clean clone |

## 4. Dependencies

```mermaid
flowchart TD
    T01[T-01 repo] --> T02[T-02 models]
    T02 --> T03[T-03 services]
    T02 --> T05[T-05 theme/routes/main stubs]
    T03 --> T04[T-04 demo dataset]
    T03 --> T07[T-07 catalog provider]
    T04 --> T07
    T05 --> T06[T-06 shared widgets]
    T05 --> ALL[all screens]
    T10[T-10 AuthProvider] --> T11[T-11 splash/onboarding]
    T10 --> T12[T-12 login/register]
    T13[T-13 HistoryProvider] --> T14[T-14 result]
    T13 --> T15[T-15 correction]
    T13 --> T16[T-16 history]
    T07 --> T08[T-08 home/your quizzes]
    T07 --> T21[T-21 enter code/quiz found]
    T07 --> T30[T-30 create details]
    T07 --> T34[T-34 manage questions]
    T20[T-20 session] --> T22[T-22 play screen]
    T22 --> T23[T-23 submit flow]
    T40[T-40 backend] --> T41[T-41 AiQuizService]
    T41 --> T24[T-24 AiQuizProvider]
    T24 --> T25[T-25 AI language/level]
    T25 --> T26[T-26 generating]
    T07 --> T42[T-42 leaderboard]
```

Until a dependency is merged, work against the Day 1 stubs and rebase afterwards.

## 5. Merge order

1. Day 1: T-02, T-05, T-03, T-04 (Dev 1) → announce contract freeze.
2. Providers: T-07 (Dev 1), T-10/T-13 (Dev 2), T-20 (Dev 3).
3. Services and backend: T-40 (Dev 5), T-41 (Dev 5).
4. Screens and widgets in any order, in small PRs.
5. T-42 leaderboard only after T-50 scenario passes.
6. Integration into `develop`, then `main` only through Dev 1.

## 6. Issues, labels, milestones

- Milestones: `Day 1 Foundations`, `Day 2 UI`, `Day 3 Data`, `Day 4 Rules and AI`, `Day 5 Integration`, `Day 6 Quality`, `Day 7 Demo`.
- Labels: `task`, `bug`, `contract-change`, `blocked`, `d1`, `d2`, `d3`, `d4`, `d5`.
- Optional: a GitHub Project board with columns Todo, In progress, In review, Done.
- Short written update three times a week (Monday, Wednesday, Friday): done, next, blocked.
