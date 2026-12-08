# Research Project Tree

## Canonical `minimal-paper` project

Initialize the four root entry files and the three resident folders `analysis/`,
`results/`, and `paper/`. Create on-demand paths only when their contents are
needed. Place images, PDFs, and detailed audits in the appropriate folders below.

```text
project/
  README.md
  AGENTS.md
  SCIENTIFIC_EXPLORATION_PROTOCOL.md
  .gitignore
  .codex/project.yaml              # on demand: path index for Word export, journal reference, or non-standard paths
  analysis/
    config.yaml                    # active computational and writing contract
    01_* ... 09_validate.py        # numbered active mainline entrypoints and validation when available
    lib/                           # on demand: reusable helper modules
    tests/                         # on demand: unit and interface tests
    archive/YYYY-MM-DD_<stage>/     # on demand: retired and one-off stage scripts
  results/
    validation.md / validation.json  # current validation verdict, either or both
    figures/                       # on demand: current publication figures, flat
      work/<fig_id>/               # on demand: contracts, .drawio, plot source CSVs, visual QA
    tables/                        # on demand: current manuscript and plot source tables
    derived/                       # on demand: intermediate datasets and models
    qa/                            # on demand: layout screenshots, offline bilingual HTML, audits, logs
    archive/YYYY-MM-DD_<stage>/     # on demand: frozen runs, prior audits, closed branches, layout migrations
  paper/
    methods_results.md
    research_assessment.md
    writing_outline.md
    manuscript.md                  # from drafting onward
    supplement.md                  # from drafting onward
    references.bib                 # from drafting onward
    manuscript.en.docx / manuscript.en.pdf
    manuscript.zh-CN.docx / manuscript.zh-CN.pdf
    supplement.en.docx / supplement.en.pdf
    supplement.zh-CN.docx / supplement.zh-CN.pdf
    translations/                  # on demand: manuscript.zh-CN.md, supplement.zh-CN.md
    review/                        # on demand
      rounds/YYYY-MM-DD_<purpose>/ # on demand: internal review rounds and annotated originals
      peer_review/                 # on demand: referee reports
    submission/YYYY-MM-DD_<journal>_<stage>/  # on demand: confirmed formal submissions and external R1/R2 packages
  data/                            # on demand: project-specific data and references
    raw/                           # on demand: read-only; shared corpora stay external, e.g. D:/dataset
    cache/                         # on demand: gitignored
    literature/                    # on demand: project reference PDFs
  slides/YYYY-MM-DD_<venue>/        # on demand: isolated academic-niceslides project
    deck.json
    facts.json
    assets/
    out/
```

- `analysis/` holds only code, configuration, and tests. Numeric prefixes order the mainline; shared helpers belong in `analysis/lib/`.
- Keep generated files under `results/` intact and regenerate them through the analysis flow.
- Place verified current Word and PDF reading copies directly in `paper/`. Keep annotated originals intact in their dated review rounds.
- Use `.codex/project.yaml` only to index paths. Keep governance and decisions in the [three paper documents](minimal-paper-project.md#path-contract).
- `README.md` is the short entry point and reproduction command list.

## Legacy compatibility

Honor existing expanded layouts when resuming them. Do not recreate legacy
`configs/`, `output/`, `notes/`, or `paper/manuscript/current/` in `minimal-paper`.
