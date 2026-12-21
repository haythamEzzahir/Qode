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
| `PORT` | no | `8080` | Listening port |

The AI client is injected, so tests use a fake client and never call a real provider or need a key. The provider is configurable because the contracts specify the endpoint, not the vendor. Each provider request times out after 25 seconds, so the single retry finishes inside the Flutter client's 60-second timeout.

The server has no authentication and listens on all IPv4 interfaces so a physical phone on the LAN can reach it. Run it only on a trusted network and never expose it publicly.

## Endpoint

`POST /api/generate` — JSON only, UTF-8.

Request:

```json
{ "language": "Dart", "level": "beginner", "count": 5 }
```

- `language`: non-empty after trim, max 30 characters.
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

Every question has exactly 4 distinct non-empty options (max 120 characters), a `correctIndex` from 0 to 3, a statement (max 300 characters) and an explanation (max 500 characters). The response length must equal `count`. The Flutter client adds ids, language, level and `source = ai`.

Errors are JSON `{"error": "<message in French>"}`: 400 invalid request, 404 unknown route, 405 wrong method (with `Allow: POST`), 502 provider failure or invalid AI output (after one retry), 500 internal error.

## Tests

```bash
cd backend
dart pub get
dart test
dart analyze
```

Tests cover request validation, French prompt content, the single retry, all 4-option/correct-index checks, HTTP status codes, and that error messages never contain the key.
