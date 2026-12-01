#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/setup-act.sh"
brew install forgejo  # GitHub's arm64 macOS runners lack nested virtualization, so the server runs natively
work="$RUNNER_TEMP/forgejo"
mkdir -p "$work/custom/conf"
cat > "$work/custom/conf/app.ini" <<EOF
WORK_PATH = $work
[database]
DB_TYPE = sqlite3
[server]
HTTP_PORT = 3000
ROOT_URL = $FORGEJO_ROOT_URL
[security]
INSTALL_LOCK = true
EOF
forgejo migrate --work-path "$work"
forgejo forgejo-cli actions register --work-path "$work" --labels docker --name therunner --secret "$FORGEJO_RUNNER_SECRET"
nohup forgejo web --work-path "$work" > "$work/forgejo.log" 2>&1 &
curl --silent --show-error --fail --retry 30 --retry-all-errors --retry-delay 5 --output /dev/null "$FORGEJO_ROOT_URL"  # empty replies happen while Forgejo is still starting
