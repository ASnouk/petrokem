#!/bin/bash
# Self-contained auto-deploy for cPanel shared hosting (no cPanel "Git Version Control" UI needed).
# Pulls origin/main and rsyncs into public_html ONLY when there is a commit not yet deployed.
#
# cPanel cron, every 5 min (*/5 * * * *) — single line:
#   cd ~ && ( [ -d petrokem-site/.git ] || git clone -q https://github.com/ASnouk/petrokem.git petrokem-site ) && /bin/bash petrokem-site/deploy/cron-autodeploy.sh >> ~/deploy.log 2>&1
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="$HOME/public_html/"
STAMP="$HOME/.petrokem_deployed_sha"

cd "$REPO"
git fetch -q origin main
git reset -q --hard origin/main
SHA="$(git rev-parse HEAD)"

if [ "$(cat "$STAMP" 2>/dev/null)" != "$SHA" ]; then
  rsync -a \
    --exclude='.git' --exclude='.gitignore' --exclude='.cpanel.yml' \
    --exclude='README.md' --exclude='deploy/' --exclude='screenshots/' \
    ./ "$TARGET"
  echo "$SHA" > "$STAMP"
  echo "$(date '+%F %T') deployed ${SHA:0:7}"
fi
