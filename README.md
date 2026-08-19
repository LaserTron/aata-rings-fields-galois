Abstract Algebra: The MATH 4043 Edition
========================================

by Tom Judson, adapted for MATH 4043
-------------------------------------

This is an edition of Thomas W. Judson's open source [GFDL](https://www.gnu.org/copyleft/fdl.html)-licensed
textbook [*Abstract Algebra: Theory and Applications*](https://github.com/twjudson/aata),
adapted for use in MATH 4043. Source is in [PreTeXt](https://pretextbook.org) format.

A full, in-book account of every change (with reasoning) lives in the book itself:
the **"About This Edition"** page early in the front matter, and the **Colophon**
at the very end of the back matter. The summary below is the developer-facing
version of the same information.

## Summary of changes from the original text

- Removed the chapters Groups, Cyclic Groups, Permutation Groups, Cosets and
  Lagrange's Theorem, Introduction to Cryptography, Algebraic Coding Theory,
  Isomorphisms, Normal Subgroups and Factor Groups, Homomorphisms, Matrix
  Groups and Symmetry, The Structure of Groups, and Lattices and Boolean
  Algebras.
- Added a new section, "Results Cited From Later Chapters," reproducing the
  specific definitions, theorems, propositions, and exercises from the removed
  chapters that are still cited later in the text, so cross-references stay
  intact without pulling in the entire original chapters.
- Reordered the remaining chapters so Group Actions and The Sylow Theorems
  immediately precede Galois Theory.
- Renamed the Preliminaries chapter to Mathematical Prerequisites, and moved
  it and The Integers to the back of the book as appendices.
- Removed the "Polynomial Codes" section (and its BCH Codes subsection) from
  Finite Fields, along with every exercise tied to coding theory.
- Removed all Sage exercises, Sage tutorial sections, and Sage-related
  introductory material throughout.
- Replaced the preface with a short piece on the significance of Galois's
  work and how this text builds toward Galois theory as its capstone.
- Updated the title page: subtitle changed to "The MATH 4043 edition," and
  the Sage Exercises and Spanish translation credits were removed.
- Replaced the brand logo with a portrait of Évariste Galois
  (`assets/cover/galois_thumbnail.jpg`, public domain, via Wikimedia Commons).
- Renamed the back matter's umbrella title from "Reference" to "Back Matter"
  now that it also holds appendix chapters, not just reference material.

These edits were made with the assistance of Claude, Anthropic's AI model,
working under the direction of the course instructor.

## Setting up the build environment

```bash
scripts/setup.sh
```

This is the one-command path: after cloning the repo, running this script creates an
isolated Python virtual environment in `.venv/` (already gitignored), installs
[pretext-cli](https://github.com/PreTeXtBook/pretext-cli) pinned to the version in
`requirements.txt`, and checks for the optional system dependencies PDF-related targets
need (`xelatex`, `pdfjam`, `zip`), printing what's missing rather than failing silently
later. It's safe to re-run at any time. All commands below assume you run them from the
repository root using `.venv/bin/pretext`.

If you'd rather do it by hand instead:

```bash
python3 -m venv .venv
.venv/bin/pip install --upgrade pip
.venv/bin/pip install -r requirements.txt
```

PDF output additionally requires a TeX installation with `xelatex` on the `PATH` (e.g. TeX Live).
The 2-up printable imposition additionally requires
[`pdfjam`](https://github.com/rrthomas/pdfjam) (part of most TeX Live installations, or
installable separately).

## Building the book

```bash
# HTML ("web") edition, output in output/web/
.venv/bin/pretext build web

# Standard single-page PDF, output at output/print/aata.pdf
.venv/bin/pretext build print

# Compact-margin, larger-font PDF meant as input to the printable booklet,
# output at output/print-compact/aata.pdf
.venv/bin/pretext build print-compact
```

`print-compact` uses `publication/publication-printable.ptx`, which is identical to the
normal publication file except it sets a tighter page geometry (`margin=0.5in`) and a
larger base font (12pt) via `publication/latex/@font-size` and
`publication/latex/page/geometry` — this reflows the LaTeX text itself into a wider,
denser column rather than just visually cropping the normal PDF.

### Nicely printable (2-up, landscape, long-edge-bound) PDF

```bash
scripts/build-printable-pdf.sh
```

This is a convenience wrapper for the two steps below — use it if `output/print-compact`
isn't already built, or if you just want the one command:

```bash
.venv/bin/pretext build print-compact   # if not already built
scripts/make-printable-pdf.sh
```

`make-printable-pdf.sh` runs `pdfjam --nup 2x1 --landscape` over
`output/print-compact/aata.pdf`, placing two consecutive pages side by side per landscape
sheet in normal reading order (no booklet/signature reordering), skipping the redundant
half-title page. Bound along the long edge, opening the finished book flat shows a spread
of two sheet-sides at once — four original pages in one view. Output:
`output/print-compact/aata-printable.pdf`.

### Packaging the web edition for upload (e.g. to cPanel)

```bash
scripts/build-web-zip.sh
```

Rebuilds `output/web` from a clean slate (pretext's build is incremental and never deletes
stale output for removed source content, so a full rebuild is the only way to guarantee no
orphaned pages), strips any macOS `.DS_Store`/`._*` junk, adds an empty `.nojekyll` file,
and zips the result to `aata-web.zip` at the repository root. Upload that zip via a cPanel
File Manager (or similar) and extract it in place.

The `.nojekyll` file is only needed if this same zip is ever deployed to a Jekyll-based host
(e.g. GitHub Pages instead of `pretext deploy`) — harmless for cPanel, but Jekyll silently
drops any directory starting with `_`, which is where the site's CSS and JS live
(`output/web/_static/`).
