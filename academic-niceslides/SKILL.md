---
name: academic-niceslides
description: Build or revise academic slides and spoken scripts from papers, theses, seminars, conferences or defences. Use for full decks, scoped slide changes, speaker notes, rehearsal-based timing and academic slide restyling.
---

# academic-niceslides

Turn research into a coherent talk with readable evidence and a natural spoken argument. Communicate in the user's language; write in the requested talk language. Read [PRESENTER.md](PRESENTER.md) before the first deck or substantial script revision. For visual work also read [styles/README.md](styles/README.md) and the chosen style's `STYLE.md`. For notes, roles, timing and saved-file checks read [references/delivery.md](references/delivery.md).

## Local setup and upstream updates

`LIB` is this folder. Use Python 3.10+ and install `requirements.txt` in a dedicated environment on each machine. Use the environment's Python wherever commands say `python3`. On Windows, reuse the environment at `$LIB/../../skill-envs/academic-niceslides/Scripts/python.exe` when present and set `$env:PYTHONUTF8 = '1'`. Use `ACADEMIC_NICESLIDES_CHROME` to override automatic Chrome detection. If Chrome is unavailable, install Chromium with `python3 -m playwright install chromium`. Fonts are bundled.

Each talk has its own project outside this skill: `deck.json`, `facts.json`, `assets/`. Copy `examples/resume/` for the engine schema. Keep generated artifacts in the talk project.

Based on [kingofwinter1994/academic_niceslides at b77c608](https://github.com/kingofwinter1994/academic_niceslides/tree/b77c608a993e65ee44120a6eceeb708a2d8d39ed). Selected changes through [5883c09](https://github.com/kingofwinter1994/academic_niceslides/tree/5883c093b3e892450cf316c723645788616961b9) cover Chinese input, line breaks, text sizing, coefficient plots and wide figures. When asked to refresh, compare staged sources with this local version and preserve the delivery workflow and per-machine setup.

## Establish the current task

- Inspect the conversation, paper, instructions, latest deck and source first. Reuse accepted style, audience, language, timing and approvals. Ask only about missing information that materially changes the work.
- For a new deck without a style preference, offer suitable options from the 17-style catalog and the [visual preview](https://github.com/mamingatzu/academic_niceslides#17-styles); render a local gallery if helpful. Preserve an existing style unless asked to change it.
- Let the scientific argument and venue determine the outline. Do not impose a chapter sequence, language, page count, word count or speaking rate. State provisional assumptions when independent work can proceed.
- **Full deck:** plan the argument and speech before detailed layout. **Scoped revision:** change requested content and its dependencies. **Notes-only:** preserve visuals, order, animation, Q&A and hidden states. **Text-only request:** return the requested script passage without rebuilding the deck.
- Use the named/latest artifact as baseline. Before rebuilding from `deck.json`, check for later PowerPoint edits. Reconcile them or edit the current PPTX directly; do not silently overwrite current changes with stale source. Preserve the original and use a new filename unless overwrite was requested.

## Produce and verify

1. **Ground the evidence.** Use the paper and available analysis outputs. Register displayed quantities in `facts.json` as `{id: {value, text, how}}`; compute them with project `analysis.py` when possible, otherwise cite the published table/figure/page in `how`. Extract empirical figures with `engine/extract.py`. Check signs, units, samples, scales and uncertainty. Clearly labeled conceptual illustrations may be authored with code/native shapes; verify their geometry and calculations separately from empirical results.
2. **Plan the argument and speech.** Give each slide a distinct job, evidence and appropriate title: a supported finding, focused question or concise concept/method title. Follow `PRESENTER.md`; no minimum word count for titles or labels. Respect an explicit request for storyboard approval before dependent work.
3. **Build.** `python3 $LIB/engine/build.py <project> --styles <slug>` writes `out/deck.html`. Use `--open gallery` when comparing styles. Set `meta.sections` and each content slide's `section` so the current chapter is visibly indicated. Declare main/Q&A/backup roles and spoken notes using the delivery reference.
4. **Lint and inspect.** `python3 $LIB/engine/lint.py <project>` must pass for built styles. Fix the deck, rather than weakening lint or shared CSS to bypass a deck failure. Run `python3 $LIB/engine/render.py <project> <slug>` and inspect `out/sheets/<slug>.png` and `out/steps/<slug>.png`. Check projection readability, section visibility, proportions, captions, legends and reveal states. Lint does not establish scientific correctness or natural speech.
5. **Export requested formats.** For PowerPoint run `python3 $LIB/engine/export_pptx.py <project> --style <slug>`. It exports native text, picture-based figures, click animations, notes and hidden states, then reopens the saved file to verify content/state. Structured notes also produce a pure-script Markdown and validation JSON. Check fonts from `out/fonts/` in the actual application. For direct PPTX revisions, independently reopen and compare against the current revision specification.
6. **Finish the deliverable.** Render the final PPTX in PowerPoint or an available compatible renderer, especially changed layouts, navigation and plots. Browser rendering does not prove PowerPoint layout. Count speech from final saved main-slide notes and estimate timing from the latest rehearsal. Deliver the requested files with a brief account of changes, validation and material issues.

## Engine content schema

Top level: `{"meta": {...}, "slides": [...]}`. Layouts: `title`, `flow`, `fig`, `models`, `paperfig`, `close`; do not invent layout names. `paperfig` can contain sourced empirical figures or explicitly labeled conceptual diagrams. See `examples/resume/deck.json` for fields.

- Displayed quantities use `{fact_id}`. Markup: `[a|term]` / `[b|term]` for series, `[c|citation]`, `[s|bold]`, `[e|accent]`, `[m|muted]`.
- Titles and slide text accept strings or objects such as `{"t":"Study design\nField experiment","size":-1}`. Use Shift+Enter in the editor for a line break and Enter to finish editing. Optional size steps range from −4 to +3. Check legibility after resizing. Slide language follows the displayed text independently of speaker notes.
- Chart kinds: `bars`, `lines`, `coef`. Preserve original estimates, intervals (including those crossing zero), units, ranges and grouping. Replot only from verified data/model output.
- A `coef` chart accepts a symmetric `lim` or explicit `xmin` and `xmax` covering every tick and interval. Each row uses fact IDs for `b`, `lo` and `hi`. Omit `se` to display only the estimate beside its interval.
- Reveals use `"at": n` on steps, notes, series, coefficient/table rows or `gap`/`sig`. Preserve existing animations; normally at most four meaningful clicks per slide.
- Figures: `"figure": {"src", "source", "text_px", "crop": [x,y,w,h], "cover": [[x,y,w,h]], "focus": {"box": [x,y,w,h], "at": 1}}`. Coordinates are fractions; cover/focus refer to the crop. Keep relevant curves, intervals and group meanings intact. Cite the panel/subset clearly without editing history.
- Layout: `"lay": {"side": "l"|"r", "split": 5–9, "valign": "start"|"center"|"end"}` on `fig`, `paperfig`, `flow`, `close`. Adjust label space and wrapping before reducing text size.
- For a panoramic `paperfig`, set `"wide": true` on the slide to put the notes below the figure. This overrides `lay` on flexible layouts. Fixed layouts retain their style settings.
- `meta.logos=[{"file","dark","alt"}]`: title logos and one consistent footer logo, preserving ratio and supplied colours. `meta.short`, `author`, `email`, `cite` control attribution; never invent contact details. `meta.link` adds a closing QR code; it need not be read aloud.
- `meta.anchor={"kind":"image","src":"assets/..."}` reuses a content-based visual; omit when unsuitable.
- `say` stores actual speaker notes. `meta.notes_format="spoken"` enforces the main three-section contract. Navigation, roles and timing are defined in [references/delivery.md](references/delivery.md).

## Guardrails and maintenance

- Preserve scientific meaning, uncertainty and meaningful negative findings. Distinguish associations, interactions and untested mechanisms; avoid causal design prescriptions from conditional associations.
- One font family per style; native text minimum 28px/14pt. Enlarge/recompose or split dense content before shrinking labels. Direct labels or a compact legend are both valid when unambiguous.
- Avoid decorative card grids, giant statistics, stock illustrations and AI-generated empirical figures. A fixed section marker is functional navigation, distinct from decorative text above a title.
- Use a returned edited `deck.json` instead of an older copy. `build.py` unpacks its `uploads`. HTML supports E for editing and N for notes; explain these only when relevant.
- PowerPoint edits do not automatically flow back to JSON. Preserve them before rebuilding. Notes-only revisions should be checked for unchanged visual content.
- For a new style or authorized engine upgrade, follow `PRESENTER.md` §15 and regression-test shared behavior. Do not change shared code merely to evade checks for one deck.
