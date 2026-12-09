#!/bin/bash
# Self-contained auto-deploy for cPanel shared hosting (CageFS: no rsync).
# Pulls origin/main and copies tracked site files into public_html ONLY when there is a commit not yet deployed.
# Excluded paths are defined in .gitattributes (export-ignore).
#
# cPanel cron, every 5 min (*/5 * * * *) — single line:
#   cd ~ && { ( [ -d petrokem-site/.git ] || git clone -q https://github.com/ASnouk/petrokem.git petrokem-site ) && cd petrokem-site && git fetch -q origin && git reset -q --hard origin/main && /bin/bash deploy/cron-autodeploy.sh; } >> ~/deploy.log 2>&1
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$HOME/public_html"
STAMP="$HOME/.petrokem_deployed_sha"

cd "$REPO"
git fetch -q origin
git reset -q --hard origin/main
SHA="$(git rev-parse HEAD)"

if [ "$(cat "$STAMP" 2>/dev/null)" != "$SHA" ]; then
  if command -v tar >/dev/null 2>&1; then
    git archive --format=tar HEAD | tar -x -C "$TARGET"
  else
    # Fallback: copy tracked files one by one, honouring export-ignore
    git ls-files | while IFS= read -r f; do
      [ "$(git check-attr export-ignore -- "$f" | awk '{print $NF}')" = "set" ] && continue
      mkdir -p "$TARGET/$(dirname "$f")" && cp -f "$f" "$TARGET/$f"
    done
  fi
  echo "$SHA" > "$STAMP"
  echo "$(date '+%F %T') deployed ${SHA:0:7}"
fi
