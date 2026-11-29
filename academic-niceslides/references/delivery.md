# Notes, navigation and delivery contract

Use this reference for spoken notes, main/Q&A/backup pages, timing and saved-file checks. User-specified formats take precedence.

## Roles and sections

Set `meta.sections` to the actual concise chapter names and each main content slide's `section` to the zero-based index. `meta.navigation="auto"` (default) shows a fixed current-section marker or highlighted rail. Use `none` only for an intentional task-specific opt-out.

- Every slide needs a unique `id`. Default `role` is `main`; title/conclusion count in the sequence `1/N` through `N/N`.
- `role: "qa"` gets `Q&A` (numbered if multiple) and does not increase N.
- `role: "backup"` gets `B1`, `B2`, etc., and is hidden by default. `hidden: false` allows a visible appendix if requested. Legacy hidden slides are inferred as backups; legacy `page_label: "Q&A"` as Q&A. Main-role slides cannot be hidden.
- `page_label` can override automatic numbering for a deliberate custom scheme; update it when slide order/count changes, otherwise omit it.
- HTML next/previous skips hidden pages; editor/gallery and static review retain them. PPTX stores actual hidden flags. Static/PDF output includes backups and has no hidden-slide behavior.

## Main notes

Set `meta.notes_format="spoken"` for formal scripts. A slide's `say` contains:

```text
SPOKEN SCRIPT:
Now let's turn to the main findings. The estimates suggest an association across both outcomes, although the strength of evidence differs.

SOURCE: Paper, Fig. 3; Table B2.

TIMING: About 40 seconds, including pauses.
```

Use complete speech, one final version, with one short source line and one approximate timing line. Do not include `PRESENTER DETAIL`, per-slide rate calculations or editing notes in main notes. Backup notes can retain technical detail. Q&A and backups do not enter the main word count.

Legacy freeform notes remain supported. Set `notes_format="freeform"` for an explicitly different user format. Otherwise, `SPOKEN SCRIPT:` on any main page requires all main notes to follow the three-section contract.

## Timing

Optional `meta.duration_seconds` is the main-talk allotment; optional `max_spoken_words` is a user-supplied hard cap. Neither has a global default. These examples illustrate fields, not recommended rates:

```json
"timing": {
  "rehearsal": {"words": 800, "seconds": 480, "includes_pauses": true},
  "extra_pause_seconds": [10, 20]
}
```

This scales a measured full rehearsal by the revised word count, then adds only *additional* pauses. `pause_seconds` is rejected here to avoid double counting. A new rehearsal is needed when figure density, language or delivery changes substantially.

For measured pure reading use `includes_pauses: false` and `pause_seconds` for the full pause/pointing/change budget. Without measurement, use provisional `reference_wpm` plus `pause_seconds`. Do not set both calibration methods. Pause values may be a nonnegative number or `[low, high]`. Clarify unknown rehearsal conditions or report timing as uncertain.

English/space-separated counts treat contractions, hyphenated terms and formatted numbers as single words. CJK notes are saved/checked but do not receive English word-based timing; use appropriate language-specific counting or rehearsal instead.

## Verify the saved file

```text
python3 engine/verify_pptx.py <project> <saved.pptx> --require-scripts
```

The exporter calls this automatically. After later edits, use it only if source JSON represents those edits. Add `--pages` for reveal-as-pages exports. The verifier reopens the PPTX and compares order/IDs, notes, page labels, native current-section text and hidden flags. It extracts main scripts once, checks an optional word cap and estimates timing from supplied calibration.

Outputs beside the PPTX:

- `<name>-script.md`: page titles and actual speech only, when structured notes exist.
- `<name>-validation.json`: file/note hashes, role/page state, words and timing warnings; keep as a verification record.

For direct PPTX revisions without matching JSON, use the saved revision specification as the comparison baseline and independently verify these properties. Render the final native file to inspect charts, text, navigation and animation. Neither this check nor HTML lint proves native layout or scientific correctness.
