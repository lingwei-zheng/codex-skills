# Selective Quality Control

Use this reference for research planning, validation, reading and writing.
Apply the sections relevant to the task and research stage.

## Reading Scope

For PDFs or long manuscripts, accept an explicit `read_scope`:

```yaml
pages: 1-8, 21-25
sections: Introduction, Results, Discussion
figures: 1-3
supplements: none
```

Review the requested scope first. Disclose what was not read or visually
inspected. Expand only when a central claim depends on material outside scope.

## Impact-First Checks

Prioritize:

1. central research question and contribution;
2. primary results, figures, and tables;
3. load-bearing method and measurement choices;
4. claims that determine the abstract, title, or conclusion;
5. changed, stale, disputed, or weakly sourced citations.

Sample lower-impact prose and references. Do not create an issue quota or audit
every sentence at equal depth.

Calibrate severity to field norms and consequence:

- `block` only when a defect invalidates a central result or inference;
- `repair` when it could materially alter interpretation or credibility;
- `note` for optional extensions and reporting preferences.

## Claim Verification

Set observable verification criteria from the scientific specification before
a new analysis. For existing results, identify the checks actually performed
without implying they were prespecified.

Trace load-bearing claims through the figure or estimate to its source/version,
sample, measure, units and uncertainty where relevant. For proportions verify
the numerator condition, eligible denominator, counting unit and weighting
against the source. A share of person-days cannot establish a share of people.
Reuse existing evidence records. Read decisive source passages and actual command
outputs; handoffs should retain source locators, not just successive summaries.
Report what each check establishes and any untested condition that could change
the conclusion. A successful run, matching exports or passing test supports only
the property checked.

For a new or changed pivotal calculation, use an independently derived small
case, trusted reference or direct check of source data as appropriate. Repeating
the implementation's assumptions in a test, or obtaining agreement from another
model, does not independently validate the claim. Scale checks to the affected
claim; reuse valid prior verification for unchanged work.

## Skeleton-First Drafting

For a new or substantially reorganized manuscript, read
`../../shared/advantage-led-research-narrative.md` and reuse or develop a compact
narrative brief:

| Leading advantage | Winning arena | Decisive evidence | Conditions where it matters | Non-story material |
|---|---|---|---|---|

Then make a compact claim skeleton:

| ID | Paragraph or section function | Claim | Evidence | Argument job | Material condition, if any |
|---|---|---|---|---|---|

Use topic sentences or claim slots to test sequence and coherence before
expanding prose. TEEL, CARS, or another rhetorical pattern may help a particular
paragraph, but no single pattern, paragraph length, or paragraph count is
mandatory across a manuscript.

A disposable `Draft 0` can be useful when the argument is unsettled. It is not
required for short edits, mature sections, or formats where the structure is
already fixed.

For empirical papers, treat the early Introduction as provisional. After the
Results and main evidence stabilize, recalibrate the final Introduction so that
its gap, contribution, and roadmap promise only what the paper actually
delivers. Paragraph count and roadmap follow the argument and the user/venue
requirements; a six-paragraph layout is optional.

Order Results by final argument logic, not by the order in which analyses were
attempted. Each prominent experiment, model, figure, or table must establish,
explain, demonstrate, distinguish, or materially bound the central advantage.
Defer or demote checks with no current argument job.

## Revision Economy

Default to the smallest coherent patch:

1. map feedback to the affected claim, paragraph, figure, table, or section;
2. preserve verified text and citations outside that scope;
3. revise locally;
4. recheck the surrounding transition and contribution map;
5. compare central claims before and after.

Rewrite a whole section only when its argument order, evidence allocation, or
section purpose is unsound. Treat claim drift as an advisory author decision
unless it creates unsupported content or contradicts the evidence.

## Evidence Reuse

Reuse verified citations with unchanged source, version and claim scope.
After revision, check added, removed or changed citations in both directions
and recheck claims whose scope changed even if the citation stayed the same.
Revisit disputed, time-sensitive or unsupported central claims.
Never convert a bounded search into a universal novelty statement:

- preferred: `Within the databases, dates, and terms searched, we found...`
- avoid: `No previous study has ever...`

## Bounded Source-Method Assessment

When a source's design affects selection, interpretation, or citation, identify
the specific design choice and the condition under which it changes the claim.
Distinguish an author-acknowledged limitation (with page/section locator) from
a reader-inferred concern (label the inference and uncertainty). For a claim
that a safeguard is absent, state which methods/supplement sections were
checked; absence from an abstract is not absence from the study. An abstract-only
read cannot support a full-methods review. Use no weakness quota or mandatory
per-paper matrix. Keep this diagnosis internal unless it materially changes
the manuscript's interpretation or required reporting.

## Optional Acronym Check

For long manuscripts or a requested terminology/terminal consistency check,
use the read-only helper when useful:

```text
python ars/scripts/check_acronyms.py --input manuscript.md --scopes body,abstract_en,abstract_zh --lang en --json-out acronym-report.json
```

Run from the academic-research skill directory; choose only scopes present in
the manuscript. See `--help` for headings, allowlists, and parser limits. Body
and each abstract are independent definition scopes. Review undefined, late,
and repeated definitions in context; findings are advisory and never a new
submission gate. `not_checked`/partial coverage is not a clean pass. The tool
does not modify the manuscript or call a model. Explain findings in the user's
language; its optional `zh-TW` report labels are not a manuscript language rule.

## Delivery

Report only:

- active stage and review scope;
- high-impact items checked;
- material gaps or blocking defects, not speculative reviewer attacks;
- local changes made;
- deferred checks and their triggers;
- material scientific choices or claim changes, their evidence, and unresolved
  author decisions under existing approval rules.

## Claim Preservation In Revision

Apply the shared [Revision Invariants](../../shared/advantage-led-research-narrative.md#revision-invariants)
to touched claims and the existing [approval rules](execution-and-approval.md)
to author decisions. Presentation quality, source support, execution completion
and reproducibility remain separate checks.

## Understanding Checks

For requested mentoring or review rehearsal, ask the author to explain a central
comparison, figure or alternative interpretation before giving feedback. Resolve
gaps using the underlying evidence, then invite a fresh explanation. Keep this
within the requested learning scope; routine analysis, editing and delivery do
not acquire a quiz or a new approval gate.
