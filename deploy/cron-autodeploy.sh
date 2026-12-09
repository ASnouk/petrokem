#!/bin/bash
# Pull from GitHub and deploy to public_html ONLY when origin/main has new commits.
# cPanel cron (every 5 min):  /bin/bash /home/petrokem/repositories/petrokem/deploy/cron-autodeploy.sh
set -euo pipefail
REPO=/home/petrokem/repositories/petrokem
cd "$REPO"
git fetch -q origin main
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]; then
  git reset -q --hard origin/main
  /usr/bin/uapi VersionControlDeployment create repository_root="$REPO" >/dev/null 2>&1
  echo "$(date '+%F %T') deployed $(git rev-parse --short HEAD)" >> /home/petrokem/deploy.log
fi
