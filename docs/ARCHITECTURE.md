# Architecture

## 1. Overview

Qode is a Flutter (Android and iOS) programming quiz app. Quiz data (quizzes, questions, attempts) lives in memory with a demo dataset, so the app works without a server. Two things are kept on the device: the onboarding flag and the local account/session. AI generation is the only network call, through a small backend that holds the AI key; if the backend is down, the demo dataset keeps the app usable.

Goals of the architecture:

- Business logic is separated from the UI and is unit-testable.
- Five developers can work in parallel with minimal file conflicts.
- Every interface between members is written down in `CONTRACTS.md`.
- The AI key never ships in the Flutter app.

## 2. Layers

```mermaid
flowchart TD
    S[screens/ — pages] --> W[widgets/ — presentational]
    S --> P[providers/ — ChangeNotifier state]
    P --> SV[services/ — pure Dart logic]
    P --> M[models/ — immutable data]
    SV --> M
    P --> D[data/ — demo dataset]
    D --> M
    SV -.HTTP only for AI.-> B[backend/ — holds AI key]
    S --> C[core/ — routes, theme]
```

| Layer | Folder | Responsibility | May import |
|---|---|---|---|
| Models | `lib/models/` | Immutable data classes and enums | `dart:*`, `flutter/foundation` |
| Services | `lib/services/` | Score, validation, quiz code, AI client, local storage wrapper | models |
| Data | `lib/data/` | Demo questions/quizzes, static leaderboard | models |
| Providers | `lib/providers/` | Shared state, calls services, `notifyListeners()` | models, services, data, `flutter/foundation` |
| Widgets | `lib/widgets/` | Reusable presentational UI, no state access | models, material |
| Screens | `lib/screens/` | Pages, read providers, navigate | providers, widgets, models, core |
| Core | `lib/core/` | Routes and theme | material, models |

Hard rules: screens never import `services/` or `data/`; widgets never access a provider; `models/` and `services/` never import Flutter UI (`lib/services/auth_storage.dart` is the only file allowed to wrap the `shared_preferences` plugin). The backend is a separate Dart package in `backend/` and is never imported by `lib/`.

## 3. Folder structure

```text
lib/
├── main.dart
├── core/
│   ├── app_routes.dart
│   └── app_theme.dart
├── models/
│   ├── level.dart
│   ├── content_source.dart
│   ├── question.dart
│   ├── question_draft.dart
│   ├── quiz.dart
│   ├── quiz_attempt.dart
│   ├── user_account.dart
│   └── leaderboard_entry.dart
├── data/
│   ├── demo_dataset.dart
│   └── demo_leaderboard.dart
├── services/
│   ├── scoring_service.dart
│   ├── question_validator.dart
│   ├── quiz_code_generator.dart
│   ├── ai_quiz_service.dart
│   └── auth_storage.dart
├── providers/
│   ├── auth_provider.dart
│   ├── quiz_catalog_provider.dart
│   ├── quiz_session_provider.dart
│   ├── history_provider.dart
│   └── ai_quiz_provider.dart
├── screens/
│   ├── splash_screen.dart
│   ├── onboarding_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── your_quizzes_screen.dart
│   ├── enter_code_screen.dart
│   ├── quiz_found_screen.dart
│   ├── create_quiz_details_screen.dart
│   ├── create_quiz_question_screen.dart
│   ├── share_quiz_screen.dart
│   ├── play_screen.dart
│   ├── leaderboard_screen.dart
│   ├── result_screen.dart
│   ├── correction_screen.dart
│   ├── history_screen.dart
│   ├── ai_language_screen.dart
│   ├── ai_level_screen.dart
│   ├── ai_generating_screen.dart
│   ├── manage_questions_screen.dart
│   └── question_form_screen.dart
└── widgets/
    ├── empty_state.dart       qode_button.dart         qode_bottom_bar.dart
    ├── quiz_card.dart         score_summary.dart       review_item.dart
    ├── attempt_tile.dart      option_tile.dart         quiz_progress_bar.dart
    ├── language_option_card.dart  level_chip.dart      question_tile.dart
    ├── confirm_dialog.dart    leaderboard_row.dart     podium.dart
backend/
├── README.md
├── pubspec.yaml
├── bin/server.dart
└── lib/                      # prompt, AI call, 4-option check, JSON response
test/                          # mirrors lib/ + backend tests
```

## 4. Domain model

```mermaid
classDiagram
    class Question {
        +String id
        +String statement
        +List~String~ options
        +int correctIndex
        +String explanation
        +String language
        +Level level
        +ContentSource source
    }
    class Quiz {
        +String id
        +String title
        +String language
        +Level level
        +List~String~ questionIds
        +ContentSource source
        +DateTime createdAt
        +String code
    }
    class QuizAttempt {
        +String id
        +String quizId
        +List~Question~ questions
        +List~int?~ answers
        +DateTime date
        +int score
        +int total
        +double percent
    }
    class UserAccount {
        +String id
        +String name
        +String email
    }
    class LeaderboardEntry {
        +String id
        +String name
        +int points
        +int quizzesPlayed
    }
    class Level {
        <<enumeration>>
        beginner
        intermediate
        advanced
    }
    class ContentSource {
        <<enumeration>>
        manual
        ai
    }
    Quiz "1" o-- "many" Question : questionIds
    QuizAttempt "1" o-- "many" Question : snapshot
    Question --> Level
    Question --> ContentSource
    Quiz --> Level
    Quiz --> ContentSource
```

`QuizAttempt` embeds copies of its questions (snapshot) instead of only ids or a quiz reference. This is how an old result stays unchanged when the catalog is edited (decision D-05). `Quiz.id` is its share code: a unique 6-character uppercase code generated automatically (decision D-07).

`QuizAttempt.questions` is always non-empty (a quiz cannot start without questions); `language` and `level` getters read the first question of the snapshot so the history can show date, language, level and score.

## 5. Screen flow

```mermaid
flowchart LR
    Splash --> Onboarding
    Splash --> Login
    Splash --> Home
    Onboarding --> Login
    Login --> Register
    Login --> Home
    Register --> Login
    Home --> YourQuizzes
    Home --> Join[Enter code]
    Join --> Found[Quiz found]
    Found --> Play
    Home --> Create[Create quiz: details]
    Create --> CreateQ[Create quiz: question]
    CreateQ --> Share
    Home --> AI[N1 AI language]
    AI --> N2[AI level and quiz]
    N2 --> N3[Generating]
    N3 --> Play
    Home --> Leaderboard
    Home --> History
    Home --> Manage[Manage questions]
    Manage --> QForm[Question form]
    Play --> Result
    Result --> Correction
    History --> Correction
    YourQuizzes --> Play
    YourQuizzes --> Share
    YourQuizzes --> Manage
    YourQuizzes --> Result
```

Routes and arguments are listed in `CONTRACTS.md` section 5.

## 6. Quiz runtime

```mermaid
sequenceDiagram
    actor U as Student
    participant SC as Start screen
    participant QC as QuizCatalogProvider
    participant QS as QuizSessionProvider
    participant PS as PlayScreen
    participant SCV as ScoringService
    participant HP as HistoryProvider
    participant R as ResultScreen

    U->>SC: open a quiz (Your Quizzes, Quiz found, AI result)
    SC->>QC: questionsOfQuiz(quizId)
    QC-->>SC: questions
    SC->>QS: start(quizId, quizTitle, questions)
    SC->>PS: pushNamed('/play')
    U->>PS: answer / next / previous
    PS->>QS: answer(optionIndex), next(), previous()
    U->>PS: submit
    PS->>QS: submit()
    QS->>SCV: score(questions, answers)
    SCV-->>QS: score (0..n)
    QS-->>PS: QuizAttempt (snapshot copy)
    PS->>HP: add(attempt)
    PS->>R: pushReplacementNamed('/result', attemptId)
```

## 7. AI generation runtime

```mermaid
sequenceDiagram
    actor U as Student
    participant A1 as N1 Language
    participant A2 as N2 Level and quiz
    participant A3 as N3 Generating
    participant AP as AiQuizProvider
    participant AS as AiQuizService
    participant B as backend
    participant QC as QuizCatalogProvider
    participant QS as QuizSessionProvider
    participant PS as PlayScreen

    U->>A1: choose language
    A1->>A2: pushNamed('/ai/level', language)
    U->>A2: choose level, count, Generate
    A2->>AP: selectLanguage / selectLevel / setCount / generate()
    A2->>A3: pushNamed('/ai/generating')
    AP->>AS: generate(language, level, count)
    AS->>B: POST /api/generate
    B-->>AS: JSON questions
    AS->>AS: 4-option check + convert to Question (source ai)
    AS-->>AP: List<Question>
    AP-->>A3: generatedQuestions ready
    A3->>QC: addAiQuiz(language, level, questions)
    QC-->>A3: Quiz (auto code)
    A3->>QS: start(quizId, quizTitle, questions)
    A3->>PS: pushNamedAndRemoveUntil('/play')
```

If the backend is unreachable or returns invalid data, `AiQuizService` throws `AiQuizException`, the provider exposes `error`, and the demo dataset remains fully usable. `cancel()` discards any in-flight result.

## 8. State ownership

| Provider | Owns | Written by | Read by |
|---|---|---|---|
| `AuthProvider` | Onboarding flag, local accounts, current session | Splash (initialize), onboarding, login, register, logout | Splash, onboarding, login, register, home greeting, history guard |
| `QuizCatalogProvider` | Quiz catalog and question catalog | Create details, question form, manage questions, AI generation success | Home, Your Quizzes, Join, Quiz found, Share, AI level, Manage, Play start |
| `QuizSessionProvider` | Quiz in progress | Start screens (`start`), Play screen (answer, navigation, submit, reset) | Play screen |
| `HistoryProvider` | Finished attempts | Play screen after submit | Result, Correction, History, Your Quizzes |
| `AiQuizProvider` | AI selection and generation state | AI screens | AI language, AI level, AI generating |

Providers are registered once in `main.dart` with `MultiProvider`. `QuizSessionProvider.start` receives the quiz and its question list as arguments, so providers do not depend on each other. `AiQuizProvider` receives `AiQuizService` in its constructor. `AuthProvider` receives `AuthStorage` (defaults to `SharedPrefsAuthStorage`).

## 9. Backend

`backend/` is a small Dart HTTP server owned by Dev 5. It exposes one endpoint:

- `POST /api/generate` — receives `{language, level, count}`, builds the prompt, calls the AI provider, verifies every question has 4 options and 1 correct answer (`correctIndex` 0–3) and returns `{questions: [...]}`.
- The AI key is read from the `AI_API_KEY` environment variable. It is never stored in code, docs or commits.
- The server never stores quizzes, attempts or accounts; quiz data stays on the device.

Runtime contract, errors and validation are specified in `CONTRACTS.md` section 4.

## 10. Design decisions

| ID | Decision | Reason |
|---|---|---|
| D-01 | `provider` + `ChangeNotifier` | Required by the subject; simple |
| D-02 | `Navigator` with named routes and arguments | Required by the subject; readable flow |
| D-03 | Quizzes/questions/attempts in memory, demo dataset at startup; onboarding flag and local account/session persisted with `shared_preferences` | Subject scope: works without a server; account stays local only |
| D-04 | AI generation through a small backend, AI key in environment | Key never ships in the app; one HTTP call only |
| D-05 | `QuizAttempt` stores a snapshot of its questions and answers | Old results must not change when questions are edited (BR-05) |
| D-06 | Logic in pure Dart `services/` with unit tests | `ScoringService`, `QuestionValidator`, `QuizCodeGenerator`, `AiQuizService` testable without UI |
| D-07 | Quiz code = `Quiz.id`: 6 uppercase chars (no ambiguous `I,O,0,1`), unique, generated automatically | Share and join by code on the same phone |
| D-08 | AI questions are validated (4 options, 1 correct), `source = ai`, labelled “Generated by AI – verify” | BR-01, BR-08 |
| D-09 | UI text in French, code and docs in English | French-speaking audience; international code |
| D-10 | AI quiz size is one of 5, 10, 15 or 20; played one question at a time | Cahier des charges feature 9 |
| D-11 | Share = copy code + static invite link `https://qode.app/q/<code>` + phone share sheet via `share_plus` | No deep-link server in scope |
| D-12 | Leaderboard uses static demo data (Weekly and All Time), built last only if the scenario works | Cahier des charges feature 8 |
| D-13 | New screens (N1–N8) have no Figma frames; built in the style of the Modern Quiz App UI frames | Cahier des charges section 2.2 |
| D-14 | Dependencies: `provider`, `shared_preferences`, `share_plus`, `http` (plus `flutter_lints`) | Approved stack for the one-week scope |
| D-15 | Theme tokens (colors, typography, radii) from Figma are centralised in `AppTheme` / `AppColors` | One style for Figma and new screens |
| D-16 | Two integration branches: `develop` (integration) and `main` (stable releases) | Cahier des charges team rules |
| D-17 | Android and iOS platform scaffolds are both kept; iOS builds require macOS with Xcode | Cross-platform requirement; the cahier des charges targeted Android phones but the team delivers both |

Changing a decision requires a PR that updates this table.
