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
#
# The wider margin on each sheet's outer edges (vs. the narrower gap
# between the two panels) is NOT done via LaTeX's twoside/mirrored-margin
# machinery: that was tried and abandoned because it requires flipping
# LaTeX's real \@twoside switch, which reactivates \cleardoublepage's
# page-forcing behavior in \frontmatter/\mainmatter/\backmatter with no
# clean way to fully suppress it (see publication/publication-printable.ptx
# for the details of what went wrong). Instead, the source PDF is built
# with a single, uniform, small margin (the desired gap width) on every
# page, and this script pads extra margin onto each page's own outer edge
# afterwards, based on its actual physical position in the file -- the
# same thing pdfjam's pairing goes by, so the two can never fall out of
# sync.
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

# Must match the source page size (letterpaper) and the left/right
# margin baked into publication/publication-printable.ptx's <geometry>.
SOURCE_WIDTH_BP=612
SOURCE_HEIGHT_BP=792
INNER_MARGIN_IN=0.2
OUTER_MARGIN_IN=0.75
PAD_BP=$(awk -v outer="$OUTER_MARGIN_IN" -v inner="$INNER_MARGIN_IN" 'BEGIN { printf "%.2f", (outer - inner) * 72 }')

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

# Drop the redundant half-title page.
pdftk "$SOURCE_PDF" cat 2-end output "$WORK_DIR/dropped.pdf"

# Split by physical position: odd positions land on each sheet's left
# panel, even positions on the right panel (pdfjam pairs sequentially).
pdftk "$WORK_DIR/dropped.pdf" cat 1-endodd output "$WORK_DIR/left.pdf"
pdftk "$WORK_DIR/dropped.pdf" cat 1-endeven output "$WORK_DIR/right.pdf"

# Pad the outer edge of each: left edge for left-panel pages, right edge
# for right-panel pages. --bbox pins the crop box to the full page so
# pdfcrop doesn't auto-detect content extents (which vary page to page);
# --margins then just adds the extra padding on top of that.
pdfcrop --quiet \
  --bbox "0 0 $SOURCE_WIDTH_BP $SOURCE_HEIGHT_BP" \
  --margins "$PAD_BP 0 0 0" --noclip \
  "$WORK_DIR/left.pdf" "$WORK_DIR/left-padded.pdf"
pdfcrop --quiet \
  --bbox "0 0 $SOURCE_WIDTH_BP $SOURCE_HEIGHT_BP" \
  --margins "0 0 $PAD_BP 0" --noclip \
  "$WORK_DIR/right.pdf" "$WORK_DIR/right-padded.pdf"

# Restore original page order (left, right, left, right, ...).
pdftk A="$WORK_DIR/left-padded.pdf" B="$WORK_DIR/right-padded.pdf" \
  shuffle output "$WORK_DIR/interleaved.pdf"

pdfjam \
  --nup 2x1 \
  --landscape \
  --paper "$PAPER" \
  --outfile "$OUTPUT_PDF" \
  "$WORK_DIR/interleaved.pdf"

echo "Wrote $OUTPUT_PDF"
