#!/usr/bin/env bash
# Proves check_rules.dart catches each kind of break: builds a throwaway copy with one break per rule.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/packages/domain/lib" "$tmp/packages/data/lib" "$tmp/apps/game/lib/features/x" "$tmp/packages/core/lib"
echo "import 'package:flutter/widgets.dart';" > "$tmp/packages/domain/lib/a.dart"
echo "import 'package:gn_data/gn_data.dart';" > "$tmp/packages/core/lib/b.dart"
echo "import 'package:supabase_flutter/supabase_flutter.dart';" > "$tmp/apps/game/lib/features/x/c.dart"
echo "import 'package:gn_data/gn_data.dart';" >> "$tmp/apps/game/lib/features/x/c.dart"
echo "final c = Color(0xFF00FF00); final s = TextStyle(fontSize: 14);" > "$tmp/apps/game/lib/features/x/d.dart"
echo "final t = DateTime.now();" > "$tmp/apps/game/lib/features/x/f.dart"
for i in $(seq 1 401); do echo "// $i"; done > "$tmp/packages/data/lib/e.dart"
out=$(dart run "$here/tool/check_rules.dart" "$tmp" 2>&1 || true)
for want in "pure Dart and must not import flutter" "must not import gn_data" "only packages/data may import supabase_flutter" \
            "only lib/bootstrap may import gn_data" "Color(0x" "font size" "401 lines" "ask a Clock"; do
  grep -q "$want" <<<"$out" || { echo "check_rules missed: $want"; echo "$out"; exit 1; }
done
echo "check_rules catches every rule."
