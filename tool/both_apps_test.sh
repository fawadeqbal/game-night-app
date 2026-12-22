#!/usr/bin/env bash
# Plays whole games between this app and the web app, against the local
# Supabase from tool/local_supabase.sh.
#
#   tool/local_supabase.sh && tool/both_apps_test.sh
#
# Needs Python with Playwright, npm, and Chrome (CHROME=/path/to/chrome).
# LUDO_GAME_DIR=/path/to/ludo-game uses a local checkout instead of GitHub.
# SUPABASE_JS=/path/to/supabase.js skips the download from npm.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [[ -z "${API_URL:-}" ]]; then
  cd "$root"
  set -a
  source <(${SUPABASE:-supabase} status -o env)
  set +a
fi

export WEB_DIR=${LUDO_GAME_DIR:-}
if [[ -z "$WEB_DIR" ]]; then
  export WEB_DIR="$work/web"
  git init -q "$WEB_DIR"
  git -C "$WEB_DIR" fetch -q --depth 1 https://github.com/fawadeqbal/ludo-game.git \
    "$(tr -d '[:space:]' < "$root/supabase/WEB_REF")"
  git -C "$WEB_DIR" checkout -q FETCH_HEAD -- index.html js css img
fi

if [[ -z "${SUPABASE_JS:-}" ]]; then
  # The version the web app asks its CDN for.
  version=$(grep -oE 'supabase-js@[0-9.]+' "$WEB_DIR/index.html" | head -1)
  (cd "$work" && npm pack --silent "@supabase/$version" >/dev/null && tar xzf ./*.tgz)
  export SUPABASE_JS="$work/package/dist/umd/supabase.js"
fi

cd "$root/apps/game"
flutter test test_live/both_apps_test.dart "$@"
