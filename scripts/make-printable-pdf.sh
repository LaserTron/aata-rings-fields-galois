#!/usr/bin/env bash
# Builds a 2-up, landscape, long-edge-bindable version of the PDF.
# Two source pages are placed side by side on each landscape sheet side,
# in normal reading order (no booklet/signature reordering). Bound along
# the long edge, opening the finished book flat shows a spread of two
# such sheet-sides at once: four original pages in one view.
#
# Page 1 (the half-title page, with just the book title/subtitle) is
# dropped: page 2 (the full title page) repeats everything on it plus
# the author and date, so keeping both wastes a panel on the sheet.
set -euo pipefail

cd "$(dirname "$0")/.."

SOURCE_PDF="output/print-compact/aata.pdf"
OUTPUT_PDF="output/print-compact/aata-printable.pdf"

if [ ! -f "$SOURCE_PDF" ]; then
  echo "Source PDF not found: $SOURCE_PDF. Run 'pretext build print-compact' first." >&2
  exit 1
fi

# Paper size can be passed as the first argument (e.g. from
# build-printable-pdf.sh); otherwise prompt interactively, falling back
# to letter when stdin isn't a terminal (e.g. non-interactive CI runs).
PAPER="${1:-}"
if [ -z "$PAPER" ]; then
  if [ -t 0 ]; then
    read -r -p "Paper size for the printable PDF [letter/a4] (default: letter): " PAPER
  fi
  PAPER="${PAPER:-letter}"
fi

case "$PAPER" in
  letter|a4) ;;
  *)
    echo "Unknown paper size: '$PAPER' (expected 'letter' or 'a4')" >&2
    exit 1
    ;;
esac

pdfjam \
  --nup 2x1 \
  --landscape \
  --paper "$PAPER" \
  --outfile "$OUTPUT_PDF" \
  "$SOURCE_PDF" 2-

echo "Wrote $OUTPUT_PDF"
