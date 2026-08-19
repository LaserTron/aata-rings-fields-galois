#!/usr/bin/env bash
# Builds a fresh copy of the web ("HTML") edition and packages it as
# aata-web.zip at the repository root, ready to upload and extract via
# a cPanel File Manager (or any other static host).
#
# output/web is removed and rebuilt from scratch first: pretext's build
# is incremental and never deletes stale output for removed source
# content, so a full rebuild is the only way to guarantee the zip has
# no orphaned pages left over from earlier edits.
set -euo pipefail

cd "$(dirname "$0")/.."

rm -rf output/web
.venv/bin/pretext build web

# Guard against macOS AppleDouble/Finder junk making it into the zip,
# in case any ever sneaks into output/web (e.g. from a downloaded
# third-party asset package).
find output/web -name '.DS_Store' -delete
find output/web -name '._*' -delete

# Harmless for cPanel; needed if this zip is ever deployed to a
# Jekyll-based host (e.g. GitHub Pages), which otherwise silently
# drops any directory starting with "_" -- including output/web/_static,
# where the site's CSS and JS live.
touch output/web/.nojekyll

rm -f aata-web.zip
(cd output/web && zip -rq ../../aata-web.zip .)

echo "Wrote aata-web.zip ($(du -h aata-web.zip | cut -f1))"
