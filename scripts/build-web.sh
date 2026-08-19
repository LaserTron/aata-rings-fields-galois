#!/usr/bin/env bash
# Rebuilds the web ("HTML") edition from a clean slate into output/web.
#
# output/web is removed first: pretext's build is incremental and never
# deletes stale output for removed source content, so a full rebuild is
# the only way to guarantee no orphaned pages are left over from earlier
# edits (e.g. renamed/removed chapters or sections).
set -euo pipefail

cd "$(dirname "$0")/.."

rm -rf output/web
.venv/bin/pretext build web

echo "Wrote output/web"
