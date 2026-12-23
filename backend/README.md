# Qode AI backend

Small stateless Dart server behind the Flutter app's single network call. It stores no quizzes, attempts or accounts, and it never returns or logs the AI key.

## Run

```bash
cd backend
dart pub get
AI_API_KEY=<key> dart run bin/server.dart
```

Environment variables:

| Variable | Required | Default | Purpose |
|---|---|---|---|
| `AI_API_KEY` | yes | — | Key for the AI provider; never commit it |
| `AI_API_URL` | no | OpenAI-compatible chat completions endpoint | Override the provider endpoint |
| `AI_MODEL` | no | `gpt-4o-mini` | Model name sent to the provider |
| `AI_REASONING_EFFORT` | no | not sent | `none` turns off thinking, for models that think by default |
| `PORT` | no | `8080` | Listening port |

### Example with DeepSeek

Save this in `backend/.env`, which git ignores, and add your key:

```bash
AI_API_KEY=
AI_API_URL=https://api.deepseek.com/chat/completions
AI_MODEL=deepseek-flash
AI_REASONING_EFFORT=none
```

Then start the server:

```bash
set -a; source .env; set +a; dart run bin/server.dart
```

The app uses `http://10.0.2.2:8080` (Android emulator) by default. On the iOS simulator, run it with `flutter run --dart-define=AI_BACKEND_URL=http://localhost:8080`.

The AI client is injected, so tests use a fake client and never call a real provider or need a key. The provider is configurable because the contracts specify the endpoint, not the vendor. Each provider request times out after 25 seconds, so the single retry finishes inside the Flutter client's 60-second timeout.

The server has no authentication and listens on all IPv4 interfaces so a physical phone on the LAN can reach it. Run it only on a trusted network and never expose it publicly.

## Endpoint

`POST /api/generate` — JSON only, UTF-8.

Request:

```json
{ "language": "Dart", "level": "beginner", "count": 5 }
```

- `language`: max 30 characters. Optional when `prompt` is present.
- `prompt`: optional, max 500 characters. What the user wants in the quiz, in their own words.
- `clarifications`: optional, max 2 items `{ "question": "...", "answer": "..." }` (max 300 characters each). The questions already asked by the AI, with the user's answers.
- `courseParts`: optional, max 20 items `{ "title": "...", "text": "..." }`, max 60,000 characters of text together. The quiz is then about this course only, on any subject, and `language` is optional.
- `level`: `beginner`, `intermediate` or `advanced`.
- `count`: `5`, `10`, `15` or `20`.

Success (200):

```json
{
  "questions": [
    {
      "statement": "Que fait le mot-clé final en Dart ?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "correctIndex": 2,
      "explanation": "Final empêche la réassignation de la variable."
    }
  ]
}
```

With a `prompt`, the response also has a `title` (max 80 characters) and a `language` (max 30), each left out when the AI gives no usable value. A prompt that is not about programming returns 400.

When a `prompt` is not clear enough, the response (200) has no `questions` but a question for the user, with up to 4 possible answers:

```json
{
  "clarification": {
    "question": "Dans quel langage voulez-vous réviser les classes ?",
    "suggestions": ["Java", "Python", "C++"]
  }
}
```

Send the same request again with the answer in `clarifications`. After 2 answers the AI no longer asks and generates the quiz.

Every question has exactly 4 distinct non-empty options (max 120 characters), a `correctIndex` from 0 to 3, a statement (max 300 characters) and an explanation (max 500 characters). The response length must equal `count`. The Flutter client adds ids, language, level and `source = ai`.

`POST /api/course` — splits a course into parts.

Request: `{ "pages": ["text of page 1", "text of page 2"] }`, max 400 pages and 120,000 characters.

Success (200), where pages start at 1 and `endPage` is included:

```json
{
  "title": "Les réseaux informatiques",
  "subject": "Réseaux",
  "parts": [
    {
      "title": "Le modèle OSI",
      "summary": "Les sept couches et leur rôle.",
      "startPage": 2,
      "endPage": 5
    }
  ]
}
```

A document that is not a course, such as an invoice, returns 400.

Errors are JSON `{"error": "<message in French>"}`: 400 invalid request, 404 unknown route, 405 wrong method (with `Allow: POST`), 502 provider failure or invalid AI output (after one retry), 500 internal error.

## Tests

```bash
cd backend
dart pub get
dart test
dart analyze
```

Tests cover request validation, French prompt content, the single retry, all 4-option/correct-index checks, HTTP status codes, and that error messages never contain the key.
