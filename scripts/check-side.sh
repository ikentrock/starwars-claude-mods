#!/usr/bin/env bash
# Checks that every mod's hooks/side.ts matches shared/side.ts. Read-only:
# it changes nothing. Fails listing each stale or missing copy; fix them by
# running scripts/sync-side.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
stale=()
for mod in */.claude-plugin/plugin.json; do
  dir="${mod%%/*}"
  if [ ! -f "$dir/hooks/side.ts" ]; then
    stale+=("$dir (hooks/side.ts missing)")
  elif ! cmp -s shared/side.ts "$dir/hooks/side.ts"; then
    stale+=("$dir")
  fi
done
if [ ${#stale[@]} -gt 0 ]; then
  echo "These mods' hooks/side.ts differ from shared/side.ts:" >&2
  for s in "${stale[@]}"; do
    echo "  - $s" >&2
  done
  echo "Run scripts/sync-side.sh to update them." >&2
  exit 1
fi
echo "All mods' hooks/side.ts match shared/side.ts."
