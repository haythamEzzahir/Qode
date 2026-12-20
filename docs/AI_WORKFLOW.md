# AI Workflow (Context Engineering)

How the team uses AI assistants (Claude Code, Copilot, ChatGPT, Cursor…) safely and consistently. The principle: give the model the smallest context that makes the task unambiguous, and review everything it produces.

## 1. Context layers

| Layer | Content | How it is loaded |
|---|---|---|
| L1 Always | `AGENTS.md` | Automatic or pasted first |
| L2 Per task | The task issue, plus the docs listed below | Pasted or referenced in the prompt |
| L3 Per change | The files to edit and their tests | Opened or attached |

Keep L1 short. Put detail in `docs/`, not in prompts.

## 2. What to load per role

| Member | L2 documents |
|---|---|
| Dev 1 | `ARCHITECTURE.md`, `CONTRACTS.md`, `SCREENS.md`, `TASKS.md` |
| Dev 2 | `CONTRACTS.md` (AuthProvider, HistoryProvider, models, widgets), `BUSINESS_RULES.md` (BR-03, BR-05, BR-07, BR-08, BR-09, BR-15), `SCREENS.md` (1–6, N4–N6) |
| Dev 3 | `CONTRACTS.md` (QuizSessionProvider, AiQuizProvider, routes, widgets), `BUSINESS_RULES.md` (BR-04, BR-10, BR-13, BR-14), `SCREENS.md` (9, 10, 14, N1–N3) |
| Dev 4 | `CONTRACTS.md` (QuizCatalogProvider, routes, widgets), `BUSINESS_RULES.md` (BR-01, BR-02, BR-07, BR-11, BR-12, BR-16), `SCREENS.md` (11–13, N7–N8) |
| Dev 5 | `CONTRACTS.md` (AiQuizService, backend API, models, leaderboard), `BUSINESS_RULES.md` (BR-01, BR-02, BR-08, BR-13, BR-17, BR-19), `TESTING.md`, `DEMO.md` |

## 3. Working rules

1. One task per session. Start a new session for the next task.
2. Ask for a plan first. Check that it touches only allowed files.
3. State the acceptance criteria and the file allowlist in the prompt.
4. Ask for tests with the code.
5. Read the whole diff. You must be able to explain every line in the demo.
6. Run `dart format .`, `flutter analyze` and `flutter test` yourself (and `dart test` in `backend/` when it changed).
7. If the AI suggests changing a contract, a model or a rule: stop and open a `contract-change` issue (approved by Dev 1).
8. Never paste secrets, API keys or personal data into a prompt.
9. Update docs in the same PR when behavior changes. Stale docs produce wrong code.
10. When the AI makes a repeated mistake, add a short rule to `AGENTS.md` through a PR.
11. AI-generated demo/AI quiz questions must be reviewed by a teammate: check the statement, the 4 options, the single correct answer and the explanation (BR-19).

## 4. Special prompts

### Figma to Flutter (one screen at a time)

Give the AI: the Figma link or a screenshot of the frame, `lib/core/app_theme.dart`, the shared widgets list from `CONTRACTS.md` section 6, and the screen contract. Ask for one screen using the shared widgets and provider APIs. Fake data goes in its own file (`lib/data/…_fake.dart`) and is removed when the screen is connected.

### Same prompt for everyone

Mention the models, the folder rules (`AGENTS.md`), “Provider only — no business logic or validation inside the screen”, “use the shared widgets from `CONTRACTS.md`”, “no new dependency”.

### Demo questions

The AI writes the questions in French for the requested language and level; a teammate verifies every question, correct answer and explanation before merge. Format: statement, exactly 4 options, `correctIndex` 0–3, explanation.

### Tests

The AI writes unit tests from the business rules of `BUSINESS_RULES.md` (score class: 4/5 = 80 %, unanswered blocks submission, editing does not change an old result).

### AI generation backend

One small endpoint receiving language, level and count, calling the AI with the key from the environment, checking the 4-option + 1-correct rule, and returning JSON per `CONTRACTS.md` section 4. Tests mock the AI client; no real key in tests.

## 5. Prompt template

```text
Task: T-XX — <title>
Goal: <one sentence>

Context (read first): AGENTS.md, docs/CONTRACTS.md (section X), docs/BUSINESS_RULES.md (BR-..), docs/SCREENS.md (frame Y)

Files you may create or edit:
- lib/...
- test/...

Acceptance criteria:
- ...
- ...

Constraints:
- Follow the signatures in CONTRACTS.md exactly.
- Do not touch other files. Do not add dependencies.

Steps:
1. Propose a short plan and wait.
2. Implement.
3. Add tests.
4. Run dart format, flutter analyze, flutter test and report results.
```

## 6. Review checklist for AI-generated code

- Matches `CONTRACTS.md` names and types
- Respects layers (no logic in widgets, no provider in widgets, no service/data import in screens)
- Handles edge cases from `BUSINESS_RULES.md`
- No unused code, no invented dependency, no `print`, no secrets
- Tests fail without the implementation and pass with it
- AI-generated quiz content verified by a teammate
