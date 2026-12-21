# Build settings per flavor

Copy an example and fill it in. The real files (`env/dev.json`, `env/prod.json`) are git-ignored and never committed.

```sh
cp env/dev.example.json env/dev.json
cd apps/game
flutter run --dart-define-from-file=../../env/dev.json
flutter build apk --release --dart-define-from-file=../../env/prod.json
```

| Key | What |
|---|---|
| `FLAVOR` | `dev` (local Supabase) or `prod` (the live project). Missing or unknown means `dev`. |
| `SUPABASE_URL` | The project's API URL. |
| `SUPABASE_ANON_KEY` | The public anon (publishable) key. Never a service key. |

CI builds with the example files, so a build never needs a secret.
