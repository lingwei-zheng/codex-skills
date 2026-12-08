# Minimal Paper Project Governance

Use this reference when a project contains `analysis/config.yaml`, `paper/` with
the three core Markdown files, and `results/`.

## Path contract

Use the [canonical tree](research-project-tree.md) for initialization. Create
on-demand paths only when needed.

| Path | Role | Update when |
|---|---|---|
| `README.md` | Short project entry point and reproduction commands | The active flow or top-line conclusion changes |
| `AGENTS.md`, `SCIENTIFIC_EXPLORATION_PROTOCOL.md`, `.gitignore` | Project instructions, scientific exploration protocol, and Git exclusions | The corresponding project policy or ignore rules change |
| `.codex/project.yaml` | Optional path index for Word export, a journal reference, or non-standard paths | An indexed path changes |
| `analysis/config.yaml` | Active analysis settings, labels, scope boundaries, and writing contract | A model, variable, time window, term, or inference rule changes |
| `analysis/01_*` through `analysis/09_validate.py` | Ordered active entrypoints, with reproducibility and governance checks when available | A computation, analysis order, or required check changes |
| `analysis/lib/`, `analysis/tests/` | On-demand reusable modules and unit or interface tests | Shared code or a tested interface changes |
| `analysis/archive/YYYY-MM-DD_<stage>/` | On-demand retired and one-off stage scripts | A script is retired from the active flow |
| `results/validation.md`, `results/validation.json` | Current validation verdict in either or both formats | Validation runs |
| `results/figures/`, `results/figures/work/<fig_id>/` | Flat current publication figures and per-figure contracts, Draw.io sources, plot source CSVs, and visual QA | A figure is built or reviewed |
| `results/tables/`, `results/derived/` | Current manuscript and plot source tables, and on-demand intermediate datasets or models | The analysis regenerates them |
| `results/qa/` | On-demand layout screenshots, offline bilingual HTML previews, interface and project audits, and logs | QA is run |
| `results/archive/YYYY-MM-DD_<stage>/` | On-demand frozen runs, prior audits, closed exploration branches, and layout-migration records | A checkpoint is preserved |
| `paper/methods_results.md` | Methods and numerical results in execution order | A method, sample, estimate, or result interpretation changes |
| `paper/research_assessment.md` | Advisor assessment, evidence ledger, contribution risk, journal ladder | Positioning, novelty evidence, or journal strategy changes |
| `paper/writing_outline.md` | Story spine, section plan, figures/tables, terminology, and claim limits | Writing logic or manuscript boundaries change |
| `paper/manuscript.md`, `paper/supplement.md`, `paper/references.bib` | English Markdown masters and bibliography from drafting onward | The draft or its references change |
| `paper/manuscript.en.*`, `paper/manuscript.zh-CN.*`, `paper/supplement.en.*`, `paper/supplement.zh-CN.*` | Current readable `.docx` and `.pdf` copies kept flat in `paper/` | An export is verified and the annotated round originals are preserved |
| `paper/translations/` | On-demand Chinese Markdown sources `manuscript.zh-CN.md` and `supplement.zh-CN.md` | The corresponding source or translation changes |
| `paper/review/rounds/YYYY-MM-DD_<purpose>/` | On-demand internal review rounds with annotated originals preserved | A new supervisor or author review round is opened |
| `paper/review/peer_review/` | On-demand referee reports from `peer-review` | A referee report is prepared |
| `paper/submission/YYYY-MM-DD_<journal>_<stage>/` | On-demand confirmed formal submission and external R1/R2 packages | A journal package is confirmed |
| `data/raw/`, `data/cache/`, `data/literature/` | On-demand project-specific read-only raw inputs, gitignored cache, and reference PDFs | The project needs local inputs, cache, or references |
| `slides/YYYY-MM-DD_<venue>/` | On-demand isolated slide projects with `deck.json`, `facts.json`, `assets/`, and `out/` | A talk project starts |

Keep `analysis/` limited to code, configuration, and tests. Regenerate machine
outputs in `results/`. Keep shared corpora external, for example in `D:/dataset`.

### Layout relocation provenance

Move files covered by frozen SHA-256 manifests byte-for-byte and preserve the historical manifests.
In `results/archive/YYYY-MM-DD_layout_migration/`, write `old,new,sha256` rows to `file_moves.csv`.
Record the before-and-after hash verification in `verification.json` in the same folder.
Use `analysis/lib/project_layout.py` to resolve pre-migration paths from `file_moves.csv`.

## Language contract

The three governance documents are a single language-controlled set. Infer the
documentation language from the user request and the project configuration. If
the project language is Chinese, keep all prose and headings in Simplified
Chinese in `paper/methods_results.md`, `paper/research_assessment.md`, and
`paper/writing_outline.md`. Keep technical identifiers, code, file paths,
journal names, citation keys, URLs, and necessary abbreviations unchanged, but
translate their surrounding explanations. Check all three files together after
any language or structure change.

## Resume protocol

1. Read `README.md` to identify the one active question and reproduction order.
2. Read `analysis/config.yaml` before interpreting any result labels.
3. Read `paper/methods_results.md` to recover the factual analysis state.
4. Read `paper/research_assessment.md` to recover the contribution and submission
   boundary.
5. Read `paper/writing_outline.md` before drafting or restructuring prose.
6. Inspect `results/` and run applicable authorized validation before reporting
   the project as current. Record operational, reproducibility, and scientific
   evidence verdicts separately; do not rerun costly experiments implicitly.

## Synchronization rules

- Keep the three core documents mutually consistent; a change to one may require
  a check of the other two.
- Preserve one main analysis line. Supporting robustness and pathway analyses are
  subordinate branches, not separate papers or competing workflows.
- Do not describe discarded development paths as part of the paper's main text.
- Preserve declared analysis windows, sample/estimand definitions, and scientific
  claim scope. Material changes require existing authorization and consistent
  analysis and governance updates; editing documents alone does not approve them.
- Treat journal advice as a recommendation ledger, not a submission decision.

## Change handoff

At the end of a work block, report the changed paths, validation verdict, and the
next writing or analysis action in the final response. Do not create a separate
handoff log when the project uses this minimal profile.

## Research Continuity

Use [the shared continuity record](../../shared/advantage-led-research-narrative.md#research-continuity)
inside the existing three documents. Keep the advantage state, fair comparison,
C#/E# evidence map, result/configuration versions, and retellable sentence in
`paper/writing_outline.md`. Keep actual execution, skipped units and contrary
observations in `paper/methods_results.md`; do not copy execution chronology into
the manuscript structure. Update the assessment only when positioning changes.

Before continuing a draft, compare its evidence dependencies against the active
configuration and result artifacts. Mark stale claims for reconciliation rather
than silently promoting an earlier finding. Distinguish candidate/support status
from verification and approval status. Use the experiment workflow's study-state
reference only for multi-session human-study management; no duplicate handoff log.

On resume, also restore the Research Continuity record's user constraints,
declined optional changes, decision locators and object/version/scope, excluded
evidence, pending approvals, and next authorized action from existing files.
Reconcile changed evidence or artifacts; do not reopen unchanged decisions or
create a parallel ledger. Independent review and existing approval gates remain.
Record supported, unsupported, and unresolved questions separately from execution
status. Carry stopped technical routes and reasons, residual branch uncertainty,
and the next valuable scientific action; no new run is implied by resumption.
