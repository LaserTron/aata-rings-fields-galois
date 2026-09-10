#!/usr/bin/env bash
# Rebuilds the EPUB edition from a clean slate into output/epub/aata.epub.
#
# output/epub is removed first: pretext's build is incremental and never
# deletes stale output for removed source content, so a full rebuild is
# the only way to guarantee no orphaned pages are left over from earlier
# edits (e.g. renamed/removed chapters or sections).
#
# pretext build (as of 2.44.0) prints a non-fatal-looking
# "PTX:BUG: an element ("bibinfo") does not know its level" message for
# every EPUB build and exits nonzero even though a complete, valid EPUB
# is written -- this traces to a pre-existing gap in PreTeXt's own core
# XSL level-lookup table (bibinfo is pure front-matter metadata that was
# never given a level mapping), not to anything in this book's content.
# So this script checks for the actual output file rather than pretext's
# exit code.
set -euo pipefail

cd "$(dirname "$0")/.."

rm -rf output/epub
.venv/bin/pretext build epub || true

if [ ! -f output/epub/aata.epub ]; then
  echo "error: output/epub/aata.epub was not produced" >&2
  exit 1
fi

echo "Wrote output/epub/aata.epub ($(du -h output/epub/aata.epub | cut -f1))"
