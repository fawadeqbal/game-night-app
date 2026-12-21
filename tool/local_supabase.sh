#!/usr/bin/env bash
# Starts a local Supabase with the production schema, for the dev flavor and
# for integration tests. The schema is owned by the web repo (ludo-game); this
# copies its supabase/migrations at the commit pinned in supabase/WEB_REF and
# lets the Supabase CLI apply them in order.
#
#   tool/local_supabase.sh            start (or restart) and apply everything
#   tool/local_supabase.sh stop       stop and remove the containers
#
# Needs Docker and the Supabase CLI (`npm i -g supabase` or `npx supabase`).
# LUDO_GAME_DIR=/path/to/ludo-game uses a local checkout instead of GitHub.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
sb=${SUPABASE:-supabase}

if [[ "${1:-}" == "stop" ]]; then
  $sb stop --no-backup
  exit 0
fi

ref=$(tr -d '[:space:]' < supabase/WEB_REF)
src=${LUDO_GAME_DIR:-}
if [[ -z "$src" ]]; then
  src=$(mktemp -d)
  trap 'rm -rf "$src"' EXIT
  git -C "$src" init -q
  git -C "$src" remote add origin https://github.com/fawadeqbal/ludo-game.git
  git -C "$src" fetch -q --depth 1 origin "$ref"
  git -C "$src" checkout -q FETCH_HEAD -- supabase/migrations
fi

rm -rf supabase/migrations
mkdir -p supabase/migrations
cp "$src"/supabase/migrations/*.sql supabase/migrations/
count=$(ls supabase/migrations | wc -l | tr -d ' ')
echo "Applying $count migrations from ludo-game@${ref:0:7}."

$sb stop --no-backup >/dev/null 2>&1 || true
# Only what the app and its tests talk to: Postgres, Auth, REST, Realtime.
$sb start -x studio,imgproxy,logflare,vector,edge-runtime,supavisor,postgres-meta,mailpit,storage-api
$sb status -o env
