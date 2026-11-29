# Academic talk design and delivery

All styles share this method. The chosen `styles/<slug>/STYLE.md` defines the visual medium; the research and audience determine the argument.

## 1. Scientific argument

Work in this order: argument, evidence, composition, visual finish. Connect background to an unresolved question, explain how the design addresses it, and develop the interpretation from results. These are narrative functions, not mandatory chapters. Theory, hypotheses, robustness and future research belong in the main talk only when they serve its scientific task.

Give each slide one clear job. Split dense material without adding repeated introductions, summaries and previews to every new page. Finding titles should state supported conclusions; questions and concise topics can introduce research questions, methods or unfamiliar concepts. Word minima do not establish title quality.

Discussion adds reasoning beyond the result list: possible explanations, implications, then the evidence boundary. Distinguish observed findings from plausible mechanisms. Do not turn conditional associations into causal effects or prescriptions. Conclusions answer the research questions and state the contribution.

## 2. Semantic source and revision scope

For engine-authored work, `deck.json` is the semantic source. For revisions, first verify it matches the current artifact; later PowerPoint edits take precedence over stale JSON. Use a new output file and preserve content, animation and hidden pages within the requested scope.

| Field | Purpose |
|---|---|
| `title` | Supported finding, focused question or useful concept/method title; normally at most two lines |
| `chart` / `steps` / `points` / `table` / `figure` | Main evidence or explanation; related panels may share a slide |
| `notes` / `caption` / `note` | Visible supporting text, labels or full sentences as appropriate |
| `section` | Index into `meta.sections`, rendered as current-section navigation |
| `say` | Speaker notes, separate from visible text |
| `role` / `hidden` | Main talk, Q&A or backup, independent of physical slide position |

Keep visible copy, speech and supporting material distinct. Do not paste removed backup detail into speech. Make accepted changes consistent across dependent titles, captions, labels and notes. Deliver clean final content.

## 3. Evidence and numbers

- Register displayed quantities in `facts.json` with the calculation or exact paper location in `how`. Distinguish reported, recomputed and conceptual values; never manufacture estimates or uncertainty.
- Preserve requested outcomes/estimates, including intervals crossing zero. Track units, standardization, adjustment set, group definitions and whether interactions come from separate models.
- An interaction changes an association across moderator levels; it does not by itself establish a benefit of changing the moderator.
- Numbers should not exceed their sentence's size. Use position, weight and series colour for emphasis.
- In speech, select only numbers essential to the evidence. Figures can carry coefficients/intervals while the speaker explains the pattern and strength of evidence.

## 4. Typography and readability

Canvas: 1920 × 1080; 1pt = 2px. One font family per style.

| Role | Default size |
|---|---|
| Content title | 56–62px |
| Body | 36px |
| Secondary text and tables | 30–32px |
| Captions, footer, chart text | At least 28px / 14pt |
| Title slide | 88–132px |

These are projection safeguards. Increase plot/label space, shorten copy or split content when needed. Confirm font substitution and wrapping in the actual exported PPTX.

## 5. Composition and section navigation

- Use the style's grid, margins, recurring title baseline and whitespace. A focal visual may contain related panels with a clear comparison.
- Reuse a content-based anchor where meaningful; logos remain attribution in a consistent location.
- Show the current section at a fixed, visible location on every main content slide. Use a restrained marker or a rail with the current chapter highlighted. A colour change alone, metadata or a hidden footer is insufficient.
- Use actual chapter names, such as Introduction, Methods, Results, Discussion, Limitations and Conclusion. Limitations may be separate or within Discussion according to the argument; no mandatory chapter or pure divider pages.
- Most styles use `.section-marker`; `rail` uses its highlighted `.secnav`. Navigation must survive native PPTX export. `meta.navigation="none"` is a deliberate opt-out for a task that does not need it, not a workaround for an invisible marker.
- Keep source, logo, page count and navigation from competing. Main numbering excludes independent Q&A and backups. Check the visible marker, not just the metadata.

## 6. Charts and concept explanations

Keep series colours stable. Use direct labels or a compact legend close to the plot, whichever is clearer. Avoid a separate legend column that shrinks evidence. Preserve axes, aspect ratio, units, groups and uncertainty. Bars start at zero; other axes follow valid scientific scales. Use shared axes for comparable panels when appropriate; explain different scales when needed.

Assume familiarity with ordinary academic charts unless told otherwise. Explain unfamiliar research concepts through intuitive comparisons; let visuals carry calculations and labels. Introduction explains what a metric represents; Methods explains how this study obtained it. Distinguish related metrics answering different questions. Use easy-to-say names orally; retain technical codes on screen when useful.

Label conceptual diagrams as conceptual examples. Check counts, areas, connectivity and arithmetic against the stated definitions. Do not present them as observations or use one unexplained low-to-high arrow for metrics with different meanings. Adapt depth to the audience: a valid calculation example on screen need not become an oral formula tutorial.

## 7. Reveals and continuity

Use `at` only for useful argumentative steps. A gap or test can follow the underlying groups; relevant uncertainty must remain available. Hidden elements reserve space so content does not jump. Normally at most four reveals; avoid a click for every bullet. Preserve existing animation in scoped revisions.

HTML presentation advances by click/arrow; `#flat` shows final states; `#expand` creates one page per click for PDF. Hidden backups remain in the editor/gallery but ordinary next/previous skips them. PPTX uses native Appear animations, or `--pages` for separate reveal pages.

## 8. Logos and attribution

Register `meta.logos` with `file`, optional `dark`, and `alt`. Title logos are at most 96px high; the first logo appears in content footers at most 48px high. Preserve ratio/colours; use a supplied light version for dark styles. Never invent affiliation, email or attribution.

Citation Card keeps its source line; place chapter navigation separately. Keep short panel/table references near the evidence. A QR code can remain visible without an oral instruction to scan it.

## 9. Empirical figures and tables

Extract paper figures with `engine/extract.py`; it records PDF hash, page, crop and text size in `assets/provenance.json`. Crop/zoom only while preserving evidence for the claim. Do not erase data, stretch axes, alter confidence bands or obscure groups. Cite selected panels rather than narrating editing steps.

The smallest extracted figure text must render at least 24px/12pt; aim larger for projection. Enlarge the plot or redraw from verified data/model output if extraction cannot be legible. Redrawing must preserve estimates, scales, grouping and uncertainty with appropriate attribution. No invented curves or AI-generated empirical results.

Tables may contain selected verified rows with a clear caption. Keep complete models in backups when needed. A caption such as “Selected coefficients from the fully adjusted models; 95% CIs” can carry display context without adding it to speech.

## 10. Spoken argument and timing

Write a continuous oral argument, usually a coherent paragraph per slide. Prefer clear subjects and concrete actions/comparisons. Split overloaded sentences without producing telegraphic fragments. Keep necessary terms such as mixed models, interaction and associated with. Use intuitive metric names instead of reading every code; expand useful abbreviations at first use.

Use natural chapter signposting and scientific transitions to help listeners locate the argument. Each opening need not be “Now”, and each ending need not summarize/preview. Ask whether the final sentence adds information or repeats why the preceding action was done. Results generally move from finding to key evidence to scientific meaning; routine axes, colours and every decimal need not be recited.

Explain scale direction and exposure definitions once. Concentrate broader observational, mechanism and context limits in Discussion, while retaining brief qualifications where results would otherwise mislead. Distinguish separate interaction models naturally. Omit production choices, display justifications and editing history from speech.

Use the latest rehearsal to estimate duration. Establish whether it measured pure reading or included pointing, pauses and slide changes; do not count pauses twice. Without measurement, use a clearly provisional rate suited to the language/speaker, not a universal default. Do not pad to a word target or cut substantive reasoning by arbitrary percentages. Reserve live margin. An estimate remains provisional until the revised talk is rehearsed.

Main notes default to `SPOKEN SCRIPT`, one-line `SOURCE` and rough `TIMING`, script first. Keep one final script only. No `PRESENTER DETAIL` on main pages unless specifically requested; backups can retain detail. See [delivery reference](references/delivery.md).

## 11. Validation

Run `engine/lint.py` for the built styles. It checks size, contrast, fonts, numeric provenance, title lines, overflow, collisions, reveal gaps, logos, figure readability and visible current sections. It does not establish scientific validity or natural delivery.

Inspect whole pages and reveal states. Check plot size, legends, outcome/moderator labels, aspect ratio, confidence bands, citations and stable markers. Contact sheets alone cannot prove small-text readability or scientific accuracy.

Reopen the final PPTX and verify saved notes, order, main numbering, Q&A, hidden backups and navigation. Inspect native rendering for new/altered pages. For notes-only edits compare visual/media/animation content with the baseline. Count only extracted final spoken main sections.

## 12. Editing and handoff

HTML: E edits, N shows notes, D numeric provenance, F fullscreen, S styles, G gallery. Click text/labels/logos/charts for contextual controls. Sidebar controls manage order, reveals, attribution, layout and `say`. Uploaded images travel in exported JSON and `build.py` unpacks them.

Use returned edited JSON rather than an older copy. PowerPoint changes are not automatically synchronized. Reconcile the latest artifact before rebuilding. For a single requested script passage return that passage directly; do not expand a scoped revision into a redesign.

## 13. PowerPoint delivery

`python3 engine/export_pptx.py <project> --style <slug>` writes native text, picture-based plots, separate logos and actual notes. It preserves declared roles/hidden states and native click reveals. `--pages` creates separate reveal pages; script verification deduplicates them.

The exporter runs `verify_pptx.py` on the saved file. Structured main notes produce `out/<slug>-script.md` (titles and actual speech only) and `out/<slug>-validation.json`. Legacy freeform notes remain supported and compared without imposing a new format. Use the supplied fonts as needed and inspect the final file in a native-compatible renderer; content checks do not replace visual/scientific review.

## 14. Common failures

- Expanding a concise title/label merely to meet a word minimum.
- Repeating purpose, summaries and previews on every page.
- Keeping both an earlier script and a final script in main notes.
- Turning introductory intuition into a formula lecture; repeating definitions instead of measurement steps in Methods.
- Discussion repeats findings or treats possible mechanisms as tested.
- Navigation exists in JSON but disappears in a style/export.
- Q&A/backups inflate main page count, word count or timing.
- Rebuilding from stale JSON loses current PowerPoint edits.

## 15. Style and engine maintenance

For a new style, copy `styles/_template/` and write its nine-part `STYLE.md` before CSS. Hooks: `data-sec`, `.section-marker`, `.secnav`, `.citeline`, `.fp`, `.prog b`, `data-role`. Use a fixed marker or highlighted rail; do not hide both. Keep navigation outside evidence areas and readable for actual chapter names.

For authorized shared-engine improvements, test existing sample decks across all 17 styles and meaningful behaviors: visible navigation, saved notes, main/Q&A/backup states, reveal exports and timing. Inspect representative native exports. Retain legacy main-only/freeform compatibility. Do not change shared code/CSS to evade a deck check. Runtime/workflow commands live in `SKILL.md`; delivery schema lives in the linked reference.
