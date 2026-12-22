# Output Format Templates

Use the [verification status rules](../references/ars_integration_guide.md#verification-status)
and [participant data safeguards](../WORKFLOW.md#participant-data) for all templates,
including `code_experiment_plan.md` and `study_protocol.md`.

## Experiment Result (from run mode)

```markdown
## Material Passport

- Origin Skill: experiment-agent
- Origin Mode: run
- Origin Date: [ISO 8601]
- Verification Status: UNVERIFIED
- Version Label: exp_result_v1

## Experiment Result

- **ID**: [unique id]
- **Type**: [training | analysis | etl | simulation | generic]
- **Status**: [completed | crashed | timeout | stopped_by_user]
- **Command**: [executed command]
- **Working Directory**: [path]
- **Duration**: [seconds]
- **Exit Code**: [int]

### Output Files

| File | Size |
|------|------|
| [path] | [size] |

### Output Summary

[Observed values and uncertainty, if available; never substitute expected values]

### Evidence Handoff

| Claim / experiment ID | Planned vs actual measurement and conditions | Execution status / skip reason | Result locator and version | Observation and experiment verification |
|---|---|---|---|---|
| [C# / E#] | [primary/secondary/exploratory; preserve original definition] | [executed/planned/skipped + reason] | [file plus table/row/metric] | [observed value; UNVERIFIED/ANALYZED/VERIFIED as justified] |

- **Material contrary observations / boundaries**: [traceable observations, none identified within stated scope, or unknown]
- **Changed configuration or evidence dependencies**: [actual changes or none]
- **Next authorized stage**: [validation/interpretation/writing, or run-only delivery]

The runner records facts. The main workflow separately assesses support for the
advantage; execution success does not establish a scientific claim.

### Anomalies Detected

[List of anomalies detected during monitoring, or "None"]
```

## Study Status (from manage mode)

```markdown
## Material Passport

- Origin Skill: experiment-agent
- Origin Mode: manage
- Origin Date: [ISO 8601]
- Verification Status: UNVERIFIED
- Version Label: study_status_v1

## Study Status

- **ID**: [unique id]
- **Type**: [survey | experiment | field_study | interview | mixed]
- **Phase**: [planning | ethics_review | collecting | collected | paused]
- **Design**: [description]
- **Progress**: [current_n] / [target_n] ([completion_rate]%)
- **Timeline**: [start] to [expected_end] — [on_track | behind | ahead]

### Ethics Status

- **Status**: [READY | ETHICS_PENDING | ETHICS_BLOCKED]
- **Blocked Items**: [list or "None"]

### Risks

[List of detected risks with suggestions, or "None"]

### Data Readiness

- **Samples**: [units and usable n per source/analysis; matched cohort when relevant]
- **Missing Rate**: [rate and denominator by relevant variable/source]
- **Format Consistent**: [yes/no]
- **Ready for Analysis**: [named analysis/branch, evidence and scope restrictions]
- **Blockers / deviations**: [affected work, protocol requirement, and next action; or "None"]
```

## Validation Report (from validate mode)

```markdown
## Material Passport

- Origin Skill: experiment-agent
- Origin Mode: validate
- Origin Date: [ISO 8601]
- Verification Status: UNVERIFIED
- Version Label: validation_v1

## Validation Report

- **Source**: [exp_id | external | manual_study; result version and claim IDs when known]
- **Experiment verification**: [UNVERIFIED | ANALYZED | VERIFIED, for the declared scope]
- **Claim scope and confidence**: [SOLID | CAUTION | RED_FLAG, with reason per affected claim/branch]
- **Hypothesis outcome**: [supported | not supported | insufficient evidence; not inferred from p-value alone]
- **Next research action**: [proceed within scope / bounded check / stop route / decision needed; scientific reason]

### Statistical Findings

| Claim / metric | Method | Estimate and uncertainty | Scientific meaning | Confidence |
|--------|------|-------|-------------|------------|
| [scope] | [method] | [estimate, interval/MCSE; test where applicable] | [magnitude, costs, boundary] | [SOLID/CAUTION/RED_FLAG + reason] |

### Warnings

| Type | Detail | Affected |
|------|--------|----------|
| [type] | [detail] | [metrics] |

### Fallacy Scan

- **Coverage**: [triggered checks performed; deferred and inapplicable checks with reasons]

| Fallacy | Severity | Detail | Recommendation |
|---------|----------|--------|----------------|
| [type] | [RED_FLAG/CAUTION/NOTE] | [detail] | [suggestion] |

### Reproducibility (if applicable)

- **Method**: [re-run deterministic | re-run stochastic | re-run environment-sensitive | not run | N/A]
- **Verdict**: [REPRODUCIBLE | PARTIALLY_REPRODUCIBLE | NOT_REPRODUCIBLE | CANNOT_VERIFY | N/A]
- **Comparison scope and criteria**: [declared outputs and justified tolerance/uncertainty; retain unresolved branches]

| Metric | Original | Re-run | Diff | Status |
|--------|----------|--------|------|--------|
| [name] | [value] | [value] | [diff] | [MATCH/WITHIN_TOLERANCE/MISMATCH] |
```
