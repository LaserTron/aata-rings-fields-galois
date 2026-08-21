#!/usr/bin/env bash
# One-command build of the printable (2-up, landscape, long-edge-bindable)
# PDF: builds the print-compact target from source, then imposes it via
# make-printable-pdf.sh. Equivalent to running both steps by hand:
#   .venv/bin/pretext build print-compact
#   scripts/make-printable-pdf.sh
set -euo pipefail

cd "$(dirname "$0")/.."

.venv/bin/pretext build print-compact
scripts/make-printable-pdf.sh "$@"
