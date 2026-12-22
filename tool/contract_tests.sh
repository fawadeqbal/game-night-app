#!/usr/bin/env bash
# Runs the data layer against the local Supabase from tool/local_supabase.sh.
#
#   tool/local_supabase.sh && tool/contract_tests.sh
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
if [[ -z "${API_URL:-}" ]]; then
  cd "$root"
  set -a
  # API_URL, ANON_KEY and SERVICE_ROLE_KEY of the local stack. They are the
  # same on every computer and open nothing but that stack.
  source <(${SUPABASE:-supabase} status -o env)
  set +a
fi
cd "$root/packages/data"
dart test test_contract/contract_test.dart "$@"
