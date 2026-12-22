---
name: peer-review
description: Use for a formal journal-style referee report on a manuscript and supplements, including critical, important and minor revisions. Supports PDF/DOCX evidence inspection and defaults to Simplified Chinese.
---

# Journal Peer Review

Produce an independent submission-stage review. Read
`../academic-research/ars/academic-paper-reviewer/WORKFLOW.md` and
`../academic-research/references/execution-and-approval.md`; preserve the
workflow's independent review and validation requirements.
Use the study's declared analysis protocol and applicable reporting standards.
Keep formal review independent of author-side exploration/framing preferences;
those preferences cannot suppress findings or waive verification.

## Workflow

1. Identify the main manuscript and available supplements; read
   `.codex/project.yaml` if present. Track reviewed, unread and unavailable items.
2. Inspect actual text and claim-bearing figures, maps, tables, equations and
   supplements with the active PDF/DOCX skills. **Attempt visual inspection
   before finalizing** when visuals support claims. If unavailable, disclose
   exactly what was not inspected and how this limits the review.
3. Apply independent lenses for question/contribution, methods/statistics,
   sampling, reproducibility, ethics/access, evidence/claims and journal fit.
   Prioritize central claims, primary figures and load-bearing method choices.
   Evaluate the strongest plausible rejection risk, but do not manufacture one.
   Check alleged omissions against the text and supplements. Judge literature
   coverage as of the reviewed version. Treat later work as optional context
   and avoid alleging omissions when dates are uncertain. Verify the identity
   and relevance of any reference you recommend.
4. Calibrate issue severity by consequence and fixability. Bind each critical
   or important issue to a page, section, figure, table, equation, supplement or
   exact claim; distinguish observed, inferred and unverifiable concerns.
5. Read `references/report-structure.md` before drafting. It owns report files,
   structure, issue counts and final checks. Follow user counts where given;
   otherwise use its defaults, with zero or one highest-risk critical issue.
   Produce only the requested report set; preserve user-edited files.

## Claim-Triggered Checks

- Plain association language is already non-causal. Correct causal verbs or
  mechanisms unsupported by design; do not demand stacked `exploratory`,
  `observational` or no-causality qualifiers.
- Judge small effects, informative nulls, method boundaries and unequal source
  counts by their evidence. Advanced methods and all-scenario PASS are not
  contribution requirements. Similarity or a new location alone is not a veto.
- Test method stacking, theory-as-label, Discussion repetition and title
  overpromise only when relevant.
- Use `../shared/field-context/` only for relevant geography/GIScience,
  GeoAI, remote-sensing or environmental/health manuscripts. Read
  `geography-publication-readiness.md` for its five gates and the needed
  `spatial-methods.md`, `environmental-health.md`, `geoai-domain.md` or
  `journal-templates/`. NORA need not be installed.
- Spatial checks (MAUP, residual dependence, weights, GWR/MGWR, spatial CV,
  transfer/boundaries) require a triggering claim or assumption. Mark an
  inapplicable requested check N/A with a reason; absence alone is not a defect.

Before delivery verify evidence pointers, issue hierarchy/counts, applicable
field gates, and visual-inspection coverage/limitations. Default Chinese
reports to Simplified Chinese; use Traditional Chinese only when requested.
