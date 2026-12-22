# Experiment To Paper Integration

The main agent coordinates the existing experiment roles and author-side paper
roles inline. Read the shared [research continuity protocol](../../../../shared/advantage-led-research-narrative.md).
This does not install another runtime, change pipeline gates, or enable external
transmission.

## Intake

Reuse the current Research Question Brief, Methodology Blueprint, configuration,
story handoff, or equivalent project files. Match meaning rather than requiring
exact heading strings. Ask only for missing information that changes execution.
Carry existing C# and E# identifiers forward. A plan is not an observed result.

## Verification Status

The **Material Passport** tracks artifact integrity under
[ARS Schema 9](../../shared/handoff_schemas.md#schema-9-material-passport-cross-stage-metadata).
New artifacts start `UNVERIFIED`. ARS controls `VERIFIED`, `STALE` and
`Integrity Pass Date`. Statistical analysis or reproduction alone cannot
change these fields or authorize a stage skip. Treat older experiment-only
labels as evidence about the run when importing prior reports.

Report **experiment verification** separately in the existing evidence table
or validation report for the specified result and version.

- `VERIFIED` only for a rerun meeting the declared reproduction criteria
  across the full reported scope.
- Otherwise `ANALYZED` if statistical interpretation was completed, or
  `UNVERIFIED` if it was not. Preserve any failed, partial or inconclusive
  [rerun verdict](reproducibility_protocol.md#step-4-verdict).

## Evidence Handoff

Use the table in `../templates/output_formats.md` beside the existing passport.
It records planned and actual work, execution/skip status, comparison conditions,
result location/version, actual observations and verification status. Empty or
unknown evidence must not be auto-filled. No result-value or paper-quality
guarantee follows from a structurally complete table.

For an experiment-backed claim, the main agent checks the exact result location
and scope. Classify the implication in ordinary language: supported, needs a
narrower claim, contradicted, or insufficient evidence. Preserve material contrary
results and primary outcomes. An evidence-backed claim can still lack a rerun.

## Authorized Continuation

1. Design roles establish the advantage hypothesis and experiment jobs.
2. Run/manage roles record actual execution and study metadata.
3. Validate only to the depth warranted by the stage and the claim.
4. The main agent updates the existing contribution/evidence map and marks any
   changed story assumptions before proceeding to the writer.
5. The writer orders evidence by argument, with traceable facts kept in the
   project records. Update dependent abstract, figures and conclusion together.

For a full research-to-paper task, continue without asking the user to copy
artifacts between internal roles. Preserve applicable experiment-retry,
scientific-parameter, ethics, independent-review and finalization approvals.
For run-only, plan-only or validation-only requests, deliver that result and stop
at the requested scope. A missing claim link blocks only dependent prose; work on
other authorized, supported sections may continue.

Use the project's scientific protocol for continuation and stopping decisions.
Carry unresolved findings and their dependencies into any authorized next stage;
the approval and verification gates above remain binding.
