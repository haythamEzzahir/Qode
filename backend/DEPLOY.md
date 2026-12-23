# Deploy the Qode AI backend for free

The backend is a small stateless Dart server, ready for a free web service.
Recommended host: **Render** (free web service, Docker). Alternative: **Koyeb**.

Once deployed, the app reaches it over HTTPS from any network: no USB
cable, no `adb reverse`, no firewall rule.

## 1. Push the branch

The Dockerfile and this guide live on a branch:

```powershell
git push -u origin chore/backend-hosting
```

## 2. Create the free service on Render

1. Create a free account at <https://render.com> (sign in with GitHub).
2. **New** → **Web Service** → connect the repository `haythamEzzahir/Qode`.
3. Fill in:
   - **Branch**: `chore/backend-hosting`
   - **Root Directory**: `backend`
   - **Runtime**: `Docker`
   - **Instance Type**: `Free`
4. Under **Environment Variables**, add (values from your local `backend/.env`):

   | Name | Value |
   |---|---|
   | `AI_API_KEY` | your key (never commit it) |
   | `AI_API_URL` | `https://api.deepseek.com/chat/completions` |
   | `AI_MODEL` | `deepseek-chat` |

   `PORT` is provided by Render: the server already reads it.
5. Click **Deploy**. The first build takes a few minutes.
6. Copy the service URL, for example `https://qode-backend.onrender.com`.

## 3. Check the deployment

Open in a browser:

```
https://qode-backend.onrender.com/api/generate
```

Expected: `{"error":"Méthode non autorisée."}` (a GET on a POST-only route).
That proves the server is up. If it is a 502 or a timeout, the free instance
is still starting: wait and retry.

## 4. Point the app at it

Rebuild once with the deployed URL, then run on the phone:

```powershell
flutter run -d R9HR2039ETJ --android-skip-build-dependency-validation --dart-define=AI_BACKEND_URL=https://qode-backend.onrender.com
```

## Things to know

- **Cold starts**: free instances sleep when idle. The first AI request can
  take 30-60 s to wake the server; retry once and it is fast.
- **Keep the key secret**: `backend/.env` is gitignored and
  `backend/.dockerignore` keeps it out of the image. Only set the key in the
  host dashboard.
- **The URL is public**: the backend has no authentication, so anyone who
  knows the URL could spend AI credits. Fine for a school demo; rotate the
  key afterwards.
- **Koyeb alternative**: same idea: create a free web service from the
  repository, root directory `backend`, Docker runtime, same three
  environment variables.
