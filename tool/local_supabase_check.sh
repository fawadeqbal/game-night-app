#!/usr/bin/env bash
# Smoke test for tool/local_supabase.sh: every migration applied, and the
# RPCs both apps call exist with the expected grants.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
db=${DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}
q() { psql "$db" -XAtqc "$1"; }

want=$(ls "$root"/supabase/migrations/*.sql | wc -l | tr -d ' ')
have=$(q "select count(*) from supabase_migrations.schema_migrations")
[[ "$have" == "$want" ]] || { echo "applied $have of $want migrations"; exit 1; }

for fn in log_client_error; do
  q "select has_function_privilege('authenticated', 'public.$fn(text,text,integer,integer,text,text,text,text)', 'execute')" |
    grep -qx t || { echo "authenticated cannot call $fn"; exit 1; }
  q "select has_function_privilege('anon', 'public.$fn(text,text,integer,integer,text,text,text,text)', 'execute')" |
    grep -qx f || { echo "anon can call $fn"; exit 1; }
done
echo "Local Supabase is up with all $want migrations."
