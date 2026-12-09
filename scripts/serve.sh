#!/usr/bin/env bash
# Purpose: show the web page WITHOUT Docker: python's tiny web server over a folder that looks
#          exactly like what nginx serves (web files + data/ + config/moods.conf).
# Usage:   scripts/serve.sh            then open http://localhost:8080/
set -u
# shellcheck source=lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"; load_config
PORT="${WEB_PORT:-8080}"
SITE=$(mktemp -d); trap 'rm -rf "$SITE"' EXIT
ln -s "$ROOT"/web/* "$SITE"/
ln -s "$DATA_DIR" "$SITE/data"
mkdir "$SITE/config"; ln -s "$ROOT/config/moods.conf" "$SITE/config/moods.conf"
echo "SysPet page: http://localhost:$PORT/   (Ctrl-C to stop)"
python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$SITE" > /dev/null 2>&1
