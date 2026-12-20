# Screens

Figma file: **Modern Quiz App UI** — only the pages listed here are used. Unused pages: Forgot password, OTP, New password, Password changed, Friends, Friends search.

## 1. Screens taken from Figma (15)

| # | Screen | Figma frame | Route | Owner |
|---|---|---|---|---|
| 1 | Splash | Logo (`8:832`) | `/` | Dev 2 |
| 2 | Onboarding 1 | `intro1` (`8:798`) | `/onboarding` | Dev 2 |
| 3 | Onboarding 2 | `intro2` (`8:1036`) | `/onboarding` | Dev 2 |
| 4 | Onboarding 3 | `intro3` (`10:1484`) | `/onboarding` | Dev 2 |
| 5 | Login | Auth section at the top of the file | `/login` | Dev 2 |
| 6 | Register | Auth section at the top of the file | `/register` | Dev 2 |
| 7 | Home | `home` (`10:1866`) | `/home` | Dev 1 |
| 8 | Your Quizzes | `Your Quizzes` (`32:7340`) | `/your-quizzes` | Dev 1 |
| 9 | Enter quiz code | `Enter Quiz code` (`35:19078`, filled state `33:14731`) | `/join` | Dev 3 |
| 10 | Quiz found | `Quizzes Found` (`35:17934`) | `/quiz-found` | Dev 3 |
| 11 | Create quiz: details | `Create Quiz` (`35:19231`) | `/create` | Dev 4 |
| 12 | Create quiz: question | `Create Quiz` (`37:20721`, last question `37:20912`) | `/create/question` | Dev 4 |
| 13 | Share quiz (code, link, share sheet) | `Quiz Question` (`39:21249`) | `/share` | Dev 4 |
| 14 | Play: question | `Quiz Question` (`39:21446`) | `/play` | Dev 3 |
| 15 | Leaderboard | `leaderboard` (`32:8379`) | `/leaderboard` | Dev 5 |

Bottom bar: **Home**, **Quizzes**, **Leaderboard**, with the center **+** button opening a sheet offering **Create quiz** (`/create`) or **AI quiz** (`/ai`). Shown on Home, Your Quizzes and Leaderboard only.

Onboarding is a single screen route with 3 pages (PageView) matching frames 2–4.

## 2. Screens to build in the same style (not in Figma, no design work this week)

| # | Screen | Content | Route | Owner |
|---|---|---|---|---|
| N1 | AI quiz: language | Grid of languages (Dart, Python, Java, JavaScript, C, SQL…) | `/ai` | Dev 3 |
| N2 | AI quiz: level and quiz | Level chips, question count (5/10/15/20), list of saved AI quizzes, “Générer un nouveau quiz” | `/ai/level` | Dev 3 |
| N3 | Generating | Loading animation, Cancel, error state with Retry | `/ai/generating` | Dev 3 |
| N4 | Result | Score x/N, percentage, notice “not a certification” | `/result` | Dev 2 |
| N5 | Correction | Each question: your answer, right answer, explanation, AI label when applicable | `/correction` | Dev 2 |
| N6 | History | Past attempts: date, language, level, score; language filter; indicators | `/history` | Dev 2 |
| N7 | Manage questions | List of questions of a quiz, add, edit, delete, empty state | `/manage-questions` | Dev 4 |
| N8 | Question form | Statement, 4 options, correct option selector, explanation, language, level, field errors | `/questions/form` | Dev 4 |

## 3. Home content mapping

| Element | Source |
|---|---|
| Greeting | `AuthProvider.currentUser?.name` |
| Featured quiz | `QuizCatalogProvider.featuredQuiz` + `questionsOfQuiz` |
| “Your Quizzes” section with Result button | `QuizCatalogProvider.quizzes` (newest first), each card opens the quiz / result / manage |
| Quiz code button | Navigates to `/join` |
| AI quiz entry | Navigates to `/ai` |
| Logout | `AuthProvider.logout()` then back to `/login` |

Home, Your Quizzes and Leaderboard share `QodeBottomBar`; the center `+` opens `showCreateQuizSheet`.

## 4. State per screen

| Screen | Watches | Calls |
|---|---|---|
| Splash | `AuthProvider` (`isInitialized`, flags) | `initialize()` on init |
| Onboarding | — | `completeOnboarding()` |
| Login | `AuthProvider` | `login()`, navigate to register |
| Register | `AuthProvider` | `register()` in form submit, `login` link not needed |
| Home | `AuthProvider`, `QuizCatalogProvider`, `HistoryProvider` | `logout()`, `session.start(...)` before `/play` |
| Your Quizzes | `QuizCatalogProvider`, `HistoryProvider` | `session.start(...)` |
| Enter code | — | local form validation only; navigates to `/quiz-found` with the normalized code |
| Quiz found | `QuizCatalogProvider` | `session.start(...)` on “Start Now” |
| Create details | — | `catalog.addQuiz(...)` then `/create/question` |
| Create question | `QuizCatalogProvider` (count/progress) | `catalog.addQuestion(...)`; on finish → `/share` |
| Share | `QuizCatalogProvider` | clipboard, `share_plus` |
| Play | `QuizSessionProvider` | `answer`, `next`, `previous`, `goTo`, `submit()`, `reset()`; after submit `history.add()` |
| Leaderboard | static data from `demo_leaderboard.dart` | tab switch only |
| Result | `HistoryProvider` | `findById(attemptId)` |
| Correction | `HistoryProvider` | `findById(attemptId)` |
| History | `HistoryProvider` | `filter(language)`, tap → `/correction` |
| AI language | `AiQuizProvider` | `selectLanguage`, navigate `/ai/level` |
| AI level | `AiQuizProvider`, `QuizCatalogProvider` | `selectLevel`, `setCount`, `generate()`, navigate `/ai/generating`; saved AI quizzes list comes from `catalog.aiQuizzes` |
| Generating | `AiQuizProvider` | `cancel()`; on success `catalog.addAiQuiz`, `session.start`, navigate `/play` |
| Manage questions | `QuizCatalogProvider` | `questionsOfQuiz`, `removeQuestion`, navigate to form |
| Question form | `QuizCatalogProvider` | `findQuestionById`, `addQuestion`, `updateQuestion` |

## 5. Screen design notes

- Colors, typography and radii come from `lib/core/app_theme.dart` (tokens read from Figma by Dev 1); new screens reuse the same tokens and shared widgets.
- Every list uses `ListView.builder` or `GridView.builder` and shows `EmptyState` when empty (BR-07).
- Every form displays field errors returned by its provider (BR-07).
- Play and Correction show the notice `ContentSource.ai.notice` for AI questions; Result always shows the “not a certification” notice (BR-08).
- AI screens are built in the same card/chip visual style as Create Quiz / Enter code.
