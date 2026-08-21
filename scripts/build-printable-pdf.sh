#!/usr/bin/env bash
# One-command build of the printable (2-up, landscape, long-edge-bindable)
# PDF: builds the print-compact target from source, then imposes it via
# make-printable-pdf.sh. Equivalent to running both steps by hand:
#   .venv/bin/pretext build print-compact
#   scripts/make-printable-pdf.sh
#
# Also cuts aata-printable-test.pdf, the first 3 double-sided sheets (6
# pages) of the full printable PDF, for checking printer settings
# (duplex alignment, margins, paper size) before committing to the
# full print job.
set -euo pipefail

cd "$(dirname "$0")/.."

.venv/bin/pretext build print-compact
scripts/make-printable-pdf.sh "$@"

FULL_PDF="output/print-compact/aata-printable.pdf"
TEST_PDF="output/print-compact/aata-printable-test.pdf"
pdftk "$FULL_PDF" cat 1-6 output "$TEST_PDF"
echo "Wrote $TEST_PDF"
