# Contributing

Rules for the 5 developers. Goal: small, reviewed, always-green changes.

## 1. Setup

```bash
git clone https://github.com/haythamEzzahir/Qode.git
cd Qode
git switch develop
flutter pub get
flutter analyze && flutter test   # must pass on a clean clone
```

## 2. Branches

The repository uses three levels:

| Branch | Role |
|---|---|
| `main` | Stable, demo-ready, tagged releases (`v0.1.0`, `v1.0.0`) |
| `develop` | Integration branch; every feature branch starts here and merges here |
| `feature/<name>` | One short-lived branch per task |

No direct push to `main` or `develop`. Every change goes through a pull request reviewed by one teammate (Dev 1 for shared files).

```bash
git switch develop && git pull
git switch -c feature/d3-play-screen        # one branch per task
# ... work, commit small and often ...
git fetch origin && git rebase origin/develop # at least once a day
git push -u origin feature/d3-play-screen
```

Then open a pull request **targeting `develop`** using the template. Only Dev 1 merges `develop` into `main` at the milestones (Day 5 feature freeze, Day 7 after QA).

## 3. Branch names

`feature/<member>-<topic>` — example: `feature/d4-manage-questions`.

Bug fixes after integration: `fix/<member>-<topic>`.
Types: `feature`, `fix`, `refactor`, `test`, `docs`, `chore`.

## 4. Commit messages (Conventional Commits)

`<type>(<scope>): <imperative summary>` — max 72 characters.

Scopes: `models`, `services`, `providers`, `theme`, `home`, `quizzes`, `join`, `play`, `result`, `review`, `history`, `create`, `share`, `questions`, `ai`, `ios`, `leaderboard`, `auth`, `ci`, `docs`.

Examples:

```text
feat(play): add progress bar
feat(join): resolve a quiz by code
test(services): cover 4/5 = 80 % score example
fix(ai): reject a question without 4 options
docs(contracts): clarify QuizCodeGenerator output
```

## 5. Pull requests

- One task = one PR. Target under 400 changed lines.
- Title follows the commit format. Link the issue (`Closes #12`).
- Fill the template. Attach a screenshot for UI changes.
- CI must be green before asking for review.
- Draft PRs are welcome for early feedback.
- Every PR is run on an Android phone or emulator and read by a teammate before merging.
- Each developer must be able to explain their own code in the demo.

## 6. Code review

| Author | Reviewer |
|---|---|
| Dev 1 | Dev 2 |
| Dev 2 | Dev 3 |
| Dev 3 | Dev 4 |
| Dev 4 | Dev 5 |
| Dev 5 | Dev 1 |

- Review within 24 hours. Check: acceptance criteria, business rules, layers, tests, readability, screenshot on a device.
- Comment on the code, not the person. Use "suggestion" for optional remarks.
- The AI quiz questions / demo dataset PRs are reviewed by a second teammate who verifies every question and explanation.
- Authors resolve every conversation before merging.

## 7. Shared files (Dev 1 only)

Theme, models, providers and router are shared files:

- `lib/core/` (theme, routes)
- `lib/models/`
- `lib/providers/`
- `lib/main.dart`

They change **only through Dev 1**. Other developers open an issue/request describing the needed change; Dev 1 makes or approves it.

## 8. Merging

- Method: **Squash and merge** into `develop`. The squash title follows the commit format.
- Author merges after one approval and green CI; delete the branch after merging.
- Dev 1 merges `develop` into `main` at feature freeze (tag `v0.5.0`) and at delivery (tag `v1.0.0`).

## 9. Branch protection (configure once)

On `main` and `develop`:

- Require a pull request with 1 approval.
- Require status check `CI / check`.
- Require conversation resolution.
- Dismiss stale approvals on new commits.
- Disallow force pushes and deletions.
- Allow squash merging only.
- Optional: require review from Code Owners.

## 10. Contracts

- `lib/models/`, `lib/core/` and `docs/CONTRACTS.md` are frozen after Day 1 foundations.
- A needed contract change goes in its own PR labeled `contract-change`, approved by Dev 1 and announced to the team before merging.

## 11. Communication

- Short written update three times a week (Monday, Wednesday, Friday): **done, next, blocked**.
- Daily sync: 10 minutes, three questions: done, next, blocked.
- Ask for help after 30 minutes of being stuck. Tell the team early when blocked.
- Control: no feature merges without a device check and a teammate review.

## 12. Good practices

- Pull and rebase before starting work and before opening a PR.
- Commit small. One logical change per commit.
- Never commit build output, IDE files, keys, `.env` files or secrets.
- Write the test with the code, not after.
- Fix a failing `develop` first, before any other work.
- Questions and explanations from the demo dataset or AI must be verified (the score is not a certification).

## 13. Definition of done

- Acceptance criteria of the task are met.
- `dart format .`, `flutter analyze`, `flutter test` pass.
- Tests added or updated.
- Docs updated when a rule or contract changed.
- PR reviewed, approved, run on a device and merged into `develop`.
