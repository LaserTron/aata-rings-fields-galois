#!/usr/bin/env bash
# One-command setup: clone the repo, run this script, and the Python
# virtual environment is ready for `pretext build web`. PDF-related
# targets need a TeX installation too; this script checks for it and
# tells you what's missing rather than failing silently later.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -d .venv ]; then
  echo "Creating virtual environment in .venv/ ..."
  python3 -m venv .venv
fi

.venv/bin/pip install --upgrade pip
.venv/bin/pip install -r requirements.txt

echo
echo "Python environment ready. Checking optional system dependencies for PDF targets..."

missing=()
if ! command -v xelatex >/dev/null 2>&1; then
  missing+=("xelatex (TeX Live or similar; needed for 'pretext build print'/'print-compact')")
fi
if ! command -v pdfjam >/dev/null 2>&1; then
  missing+=("pdfjam (part of most TeX Live installs; needed for scripts/make-printable-pdf.sh)")
fi
if ! command -v zip >/dev/null 2>&1; then
  missing+=("zip (needed for scripts/build-web-zip.sh)")
fi

if [ "${#missing[@]}" -eq 0 ]; then
  echo "All optional system dependencies found."
else
  echo "Missing (only needed for the targets noted; HTML build works without them):"
  for m in "${missing[@]}"; do
    echo "  - $m"
  done
fi

echo
echo "Setup complete. Try: .venv/bin/pretext build web"
