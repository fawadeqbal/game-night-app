#!/usr/bin/env bash
# Builds the browser test version on Vercel, which starts it in apps/game/web
# (see the vercel.json there). The build settings are the project's
# environment variables, with the names in env/README.md.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sed -n 's/^ *flutter-version: *//p' "$root/.github/workflows/ci.yml" | head -1)
sdk=$(mktemp -d)/flutter
git clone --quiet --depth 1 --branch "$version" https://github.com/flutter/flutter.git "$sdk"
export PATH="$sdk/bin:$PATH"
flutter config --no-analytics >/dev/null

cd "$root"
python3 - <<'PY'
import json, os
names = ["SUPABASE_URL", "SUPABASE_ANON_KEY"]
settings = {name: os.environ[name] for name in names}
# Without these there are no notifications.
firebase = ["API_KEY", "PROJECT_ID", "SENDER_ID", "WEB_APP_ID", "WEB_PUSH_KEY"]
settings |= {f"FIREBASE_{name}": os.environ.get(f"FIREBASE_{name}", "") for name in firebase}
with open("env/prod.json", "w") as file:
    json.dump({"FLAVOR": "prod", **settings}, file)
PY
flutter pub get
python3 tool/web_build.py --env env/prod.json
mv apps/game/build/web apps/game/web/out
