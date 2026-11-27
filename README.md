# talks

Quarto revealjs slide decks. Each deck is one `.qmd` file in `decks/`.

    talks/
      _quarto.yml            shared settings (size, transition, output to docs/)
      index.qmd              landing page (list the decks you want visible)
      assets/theme.scss      shared theme: section colors, callouts, flow boxes
      assets/images/         figures, one subfolder per deck
      decks/
        2026-11-llnl-data-science.qmd
        _template.qmd        starter for the next talk (never rendered)
      docs/                  rendered output (created by quarto render, committed)

## Work on a deck
    quarto preview decks/2026-11-llnl-data-science.qmd    # live preview, one deck
    quarto render decks/2026-11-llnl-data-science.qmd     # render just this deck
    quarto render                                         # render everything

Speaker notes: press `S` in the browser. PDF backup: open the .html, add `?print-pdf`
to the URL, then Print > Save as PDF (margins none, background graphics on).

## New talk
    cp decks/_template.qmd decks/2027-01-topic.qmd

Name decks `YYYY-MM-topic.qmd` so they sort by date.

## Publish (GitHub Pages)
1. `quarto render`, then commit `docs/` and push.
2. GitHub: Settings > Pages > Deploy from a branch > `main` / `/docs`.
3. Each deck gets its own link:
   `https://franceslinyc.github.io/talks/decks/2026-11-llnl-data-science.html`

Notes on visibility: Pages publishes everything in `docs/`, so every rendered deck is on
the web for anyone with its link, whether or not `index.qmd` lists it. For an
employer-specific deck, either render and share it only when needed, or keep the repo
private and share the rendered `.html` / PDF directly.
