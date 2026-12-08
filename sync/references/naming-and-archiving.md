# Naming And Archiving Protocol

Use this protocol whenever `sync` creates, renames, or archives research outputs.

## Current Versus Archived

- Keep current generated outputs in `results/` and verified current Word/PDF
  reading copies flat in `paper/`.
- On request or for a reproducible submission checkpoint, copy or move the
  completed result batch into `results/archive/YYYY-MM-DD_<purpose>/`.
- Preserve internal review rounds and annotated originals in
  `paper/review/rounds/YYYY-MM-DD_<purpose>/`.
- Store confirmed formal journal submissions and external R1/R2 packages in
  `paper/submission/YYYY-MM-DD_<journal>_<stage>/`.
- Retain the batch that supports the reported result, manuscript revision,
  coauthor exchange, submission package, reviewer response, or reproducible run.
- Do not archive every incidental preview or temporary file.
- Do not overwrite a prior archive. Create a new dated version.

For existing expanded projects, honor `output/current/` and `output/archived_runs/` where already in use.

## File Names

Do not use ambiguous names such as:

- `final.docx`
- `final_v2.docx`
- `real_final.docx`
- `latest`
- `updated`
- `test`

Keep the standard names for current files. Use this pattern for dated or
versioned files that need distinguishing names.

`YYYY-MM-DD_vNN_filetype_short_description.ext`

Examples:

- `2026-05-12_v02_manuscript_main_after_coauthor_comments.docx`
- `2026-05-20_v03_Table2_model_performance.xlsx`
- `2026-05-20_v03_Figure3_calibration_plot.pdf`

Keep analysis version labels readable, for example
`v02_add_clinical_covariates`. Increment `vNN` when the output meaningfully
changes, not after every save.

## Archive Batch Names

Name each results archive `YYYY-MM-DD_<purpose>` using a short stage or purpose.
Add a version to the purpose when needed to distinguish batches on the same date.

Keep related tables, figures, reports, and machine-readable outputs from the same
run together. Do not mix outputs produced with materially different configs.

## Archive Procedure

1. Confirm which files form one reproducible output batch.
2. Record the scripts or notebooks, configs, inputs, and purpose.
3. Create a dated archive folder and add a version if needed.
4. Preserve the outputs without overwriting an earlier batch.
5. Add a short provenance note using
   [archived-run-readme-template.md](archived-run-readme-template.md).
6. Record the archive path and its significance in the relevant governance
   document or existing legacy log.
7. Keep current working copies at their standard paths.

An archive records what was produced and with which settings. Git records code
and text changes. Governance documents record the decisions and their rationale.
