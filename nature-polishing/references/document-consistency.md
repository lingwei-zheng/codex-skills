# Document Consistency Protocol

Use this protocol for a whole manuscript, multiple sections, or repeated
polishing rounds. Do not create ledgers for a narrow sentence-level request.

## Terminology Ledger

Track terms whose wording affects scientific meaning, discoverability, or
cross-section consistency.

| Concept | Preferred term | Allowed variant | Avoid | First definition | Notes |
|---|---|---|---|---|---|

Rules:

- Select the preferred term from the user's manuscript, target field, or stated
  terminology policy; do not normalize a specialist term from memory alone.
- Preserve established abbreviations after their first definition.
- Treat variable names, exposure definitions, spatial units, outcome labels,
  population labels, and model names as protected terminology.
- Use an allowed variant only when repetition would harm readability and the
  variant cannot change interpretation.
- Flag unresolved term conflicts rather than silently choosing between
  substantively different meanings.
- Name models, variables, and groups by what they contain, and check each label
  against its usual meaning in the target readers' field. A label that denotes
  something else there, such as `severity` for an exposure-level adjustment or
  `schedule` for wave participation, invites misreading.
- At first use, define heterogeneous categories by their membership, and state
  scope when a common term could be read narrowly or broadly, for example
  education `attended` versus `completed`.
- Follow the measurement instrument for demographic and survey terms, such as
  `gender` when the questionnaire asked for gender, rather than substituting a
  neighbouring construct.
- Place scope qualifiers such as `recorded`, `available`, or `self-reported`
  where they change meaning: at definition, in missing-data statements, and in
  denominators. Do not repeat them at every later mention.

## Claim-Strength Ledger

Track central and repeated claims so polishing does not strengthen or weaken them
across sections.

| Claim ID | Evidence type | Supported verb | Required qualifier | Sections | Prohibited upgrade |
|---|---|---|---|---|---|

Use stable IDs such as `C1`, `C2`, and `C3`. Record:

- whether the evidence is descriptive, associational, predictive, quasi-causal,
  experimental, mechanistic, or interpretive;
- the strongest verb the evidence supports;
- population, place, time, scale, or design qualifiers that must remain;
- every section where the claim appears;
- upgrades that are not supported, such as association to causation or sample
  findings to universal generalisation.

Record only qualifiers that change interpretation. Do not turn a study-level
design label into a phrase that must be repeated with every claim. When
`associated with` already sets the correct evidence level, leave
`Required qualifier` empty unless scope, timing, population, post hoc status, or
another independent boundary matters.

## Cross-Section Check

Before delivery:

1. Compare title, abstract, Introduction contribution, Results, Discussion, and
   Conclusion against the claim-strength ledger.
2. Confirm that repeated quantities, sample descriptions, spatial units, model
   names, and abbreviations are consistent.
3. Confirm that the Discussion and Conclusion do not exceed the strongest claim
   supported in the Results.
4. Confirm that a wording improvement has not removed a necessary boundary.
5. After body revisions change results, numbers, or scope, recheck every
   abstract language version, title, and conclusion against the current evidence.
   Remove stale claims; do not require all secondary results in the abstract.
6. Keep excluded sources out unless the recorded reason has been resolved and
   the affected claim reverified; old bibliography membership is not clearance.
7. Report unresolved conflicts with their section locations.

Keep the ledgers as working state. Show the full tables only when the user asks
for an audit trail; otherwise report concise consistency flags.

## Revision Comparison

Use the shared narrative protocol's Revision Invariants for touched central
claims. Compare before/after numbers and units, direction and negation,
comparison conditions, uncertainty, population/time/scale, causal meaning, and
citation ownership. Preserve scientific strength in both directions. Numeric
token equality alone cannot establish semantic equivalence.

Reordering, clearer advantage statements and removal of redundant qualifiers
are ordinary edits. A required qualifier is one that changes interpretation,
not every hedge in the original. Mark a substantive unsupported change and
resolve it under existing author-decision rules; do not create a per-sentence
approval workflow. An unsupported assertion needs evidence, accurate attribution,
omission or a material-gap marker, not cosmetic hedging.

For a long manuscript where acronym checking adds value, use the optional
[read-only acronym check](../../academic-research/references/selective-quality-control.md#optional-acronym-check).
Keep body and abstract definitions independent; findings are advisory.
