#!/bin/zsh
# Usage: ./render-pdf.sh [decks/deck.qmd]  -> writes deck.pdf next to the .qmd
#
# HOW IT WORKS (one pass, not page by page)
#   1. Back up the .qmd, assets/theme.scss and the rendered HTML to a temp dir.
#   2. Apply the PDF-only tweaks below to the .qmd and theme.scss.
#   3. quarto renders the deck to one HTML file (docs/decks/<name>.html).
#   4. Headless Chrome prints that HTML to a single PDF using reveal.js's
#      "?print-pdf" mode. Requires Google Chrome in /Applications.
#      Chrome sometimes fails and leaves a ~1 KB PDF, so the print is retried
#      up to 3 times until the file is > 100 KB.
#   5. RESTORE: the backups are copied back (also on error or Ctrl-C, via
#      trap), so the .qmd and theme.scss end up exactly as they were before.
#      Only the PDF is a new/changed output.
#
# PDF TWEAKS (applied automatically in step 2, reverted in step 5)
#   - Footnotes: `reference-location: block` is added to the deck's YAML. The
#     default margin footnotes are not printed, leaving only a superscript.
#   - Footnote numbers/size: CSS appended to theme.scss restarts the list on
#     each slide (Quarto numbers footnotes across the whole deck, but slides
#     cite them as 1, 2, ...) and shrinks them so long ones stay on the slide.
#   - {.scrollable} is removed: scrolling does not exist in a PDF, so content
#     overflows or spills onto an extra blank page.
#   - {.placeholder} wrapper divs around images are removed: Chrome drops the
#     image when printing.
#
# DECK-SPECIFIC FIXES (slide positions/sizes; edit the list in the python block)
#   - Images placed with {.absolute}: use top=/right=/left= (slide is
#     1280x720 px) and a smaller width so they stay above the footnotes.
#     `bottom=` pushed images off the page.
#   - Images in columns: use {.nostretch style="height:480px; width:auto;"}
#     to keep the aspect ratio. Setting only height=... stretched the image.
#   When a new slide looks wrong in the PDF, add a (old, new) pair to REPLACEMENTS.
#
# HOW TO CHECK THE RESULT (R, pdftools)
#   f <- "decks/<name>.pdf"
#   length(pdftools::pdf_text(f))                    # page count
#   which(nchar(trimws(pdftools::pdf_text(f))) < 5)  # near-empty pages
#   pdftools::pdf_convert(f, pages = 9, dpi = 50)    # render a page to PNG, view it
#   Note: a slide with only an image has little text, so check it visually.
set -e
cd "$(dirname "$0")"
qmd="${1:-decks/2026-11-llnl-data-science.qmd}"
name="${qmd:t:r}"
scss="assets/theme.scss"
html="docs/${qmd:h}/$name.html"
out="$PWD/${qmd:h}/$name.pdf"

# --- 1. backup + guaranteed restore -----------------------------------------
bak="$(mktemp -d)"
cp "$qmd" "$bak/deck.qmd"
cp "$scss" "$bak/theme.scss"
[[ -f "$html" ]] && cp "$html" "$bak/deck.html"
restore() {
  cp "$bak/deck.qmd" "$qmd"
  cp "$bak/theme.scss" "$scss"
  [[ -f "$bak/deck.html" ]] && cp "$bak/deck.html" "$html"
  rm -rf "$bak"
  echo "Restored $qmd, $scss and $html"
}
trap restore EXIT

# --- 2. apply PDF tweaks ----------------------------------------------------
cat >> "$scss" <<'EOF'

/* PDF-only (render-pdf.sh): footnotes sized and numbered per slide */
.reveal .footnotes { font-size: 0.5em; }
.reveal .footnotes ol { margin: 0; }
.reveal .slides section > aside:not(.notes) ol { list-style: none; counter-reset: fn; padding-left: 0; }
.reveal .slides section > aside:not(.notes) ol > li { counter-increment: fn; }
.reveal .slides section > aside:not(.notes) ol > li::before { content: counter(fn) ". "; }
.reveal .slides section > aside:not(.notes) ol > li > p { display: inline; }
EOF

python3 - "$qmd" <<'EOF'
import re, sys
p = sys.argv[1]
s = open(p).read()

# Footnotes inline at the bottom of the slide
s = s.replace("  revealjs:\n", "  revealjs:\n    reference-location: block\n", 1)
# No scrolling in PDF
s = s.replace(" {.scrollable}", "")
# Drop {.placeholder} wrappers around images
s = re.sub(r"::: \{\.placeholder\}\n(!\[.*?\n)::: *\n", r"\1", s)

# Deck-specific (old, new) fixes; add more pairs as needed
REPLACEMENTS = [
    ('{.absolute bottom=20 left=0 width="88%"}', '{.absolute top=420 left=0 width="70%"}'),
    ('{.absolute bottom=80 right=10 width="40%"}', '{.absolute top=490 right=10 width="32%"}'),
    ('{.absolute bottom=80 right=10 width="45%"}', '{.absolute top=500 right=10 width="32%"}'),
    ('::: {.column width="48%"}\n![](../images/coverage_w_rho.png)',
     '::: {.column width="42%"}\n![](../images/coverage_w_rho.png){.nostretch style="height:480px; width:auto;"}'),
    ('::: {.column width="24%"}\n![](../images/coverage_alp_be.png)',
     '::: {.column width="30%"}\n![](../images/coverage_alp_be.png){height=340px}'),
]
for old, new in REPLACEMENTS:
    if old not in s:
        print("WARNING: not found, skipped:", old[:60])
    s = s.replace(old, new)
open(p, "w").write(s)
EOF

# --- 3-4. render HTML, print to PDF -----------------------------------------
quarto render "$qmd" --to revealjs
for try in 1 2 3; do
  rm -f "$out"
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu \
    --no-pdf-header-footer --allow-file-access-from-files \
    --run-all-compositor-stages-before-draw --virtual-time-budget=60000 \
    --print-to-pdf="$out" \
    "file://$PWD/$html?print-pdf" >/dev/null 2>&1 || true
  # A failed print leaves a ~1 KB file; retry
  [[ -f "$out" && $(stat -f%z "$out") -gt 100000 ]] && break
done
echo "Wrote ${qmd:h}/$name.pdf"
# --- 5. restore runs automatically on exit (trap) ---------------------------
