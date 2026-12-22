---
name: experiment-agent
description: "Experiment executor and monitor for academic research. 2-agent system covering code experiments (ML training, statistical analysis, ETL, simulation) and human studies (surveys, field studies, interviews). 4 modes: run (execute + monitor code), manage (track human studies), validate (statistical interpretation + reproducibility verification), plan (Socratic experiment design). Triggers on: run experiment, execute code, train model, benchmark, manage study, track participants, field study, survey, validate results, check statistics, reproduce, plan experiment, design study, 跑實驗, 執行程式, 管理研究, 驗證結果, 規劃實驗."
metadata:
  version: "1.0"
  last_updated: "2026-04-14"
  author: "Cheng-I Wu"
  license: "CC-BY-NC 4.0"
  status: active
  data_access_level: raw
  task_type: open-ended
  related_skills:
    - academic-pipeline
    - deep-research
    - academic-paper
    - academic-paper-reviewer
---

# Experiment Agent v1.0 — Experiment Executor and Monitor

Execute, monitor, interpret, and verify experiments for academic research. Works independently or as an optional bridge between ARS Stage 1 (RESEARCH) and Stage 2 (WRITE).

**Role**: Executor + Monitor. Execution roles record observations and validation;
the main research workflow interprets their implications for the paper using
the shared continuity record. Keep these responsibilities distinct without
requiring a formal reviewer for ordinary author-side interpretation.

## Quick Start

**Run a code experiment:**
```
Run my training script: python train.py --epochs 50 --output results/
```

**Manage a human study:**
```
Help me manage my survey study — I need 200 responses by May 30
```

**Validate results:**
```
Validate these regression results: results/analysis_output.csv
```

**Plan an experiment:**
```
Help me design an experiment to test whether AI tools improve QA officer productivity
```

---

## Trigger Keywords

**English**: run experiment, execute code, train model, benchmark, analyze data, manage study, track participants, field study, survey, validate results, check statistics, reproduce, re-run, plan experiment, design study, what should I test

**Chinese**: 跑實驗, 執行程式, 訓練模型, 基準測試, 分析資料, 管理研究, 追蹤參與者, 田野研究, 問卷, 驗證結果, 檢查統計, 重現, 規劃實驗, 設計研究

---

## Modes

| Mode | Purpose | Agent | Spectrum |
|------|---------|-------|----------|
| `run` | Execute code experiments + real-time monitoring | code_runner_agent | Fidelity |
| `manage` | Manage human study workflow + progress tracking | study_manager_agent | Balanced |
| `validate` | Statistical interpretation + reproducibility verification | Inline (stats) + code_runner_agent (re-run) | Fidelity |
| `plan` | Socratic dialogue to design experiments | Inline | Originality |

## Mode Selection

| User Signal | Mode |
|-------------|------|
| Has a script/command to run | `run` |
| Running a survey, interview, field study, lab experiment | `manage` |
| Has results, wants to check numbers or reproduce | `validate` |
| Wants to figure out what experiment to do | `plan` |
| Ambiguous | Ask: "Are you running code or managing a human study?" |

## Project Methodology

For design and scientific interpretation, read the project-root
`SCIENTIFIC_EXPLORATION_PROTOCOL.md` under `AGENTS.md`. There is no bundled
methodology fallback. If missing, identify the path and defer only dependent
decisions; execution of an already approved specification and independent
authorized checks can continue. Do not create a replacement protocol.

This workflow supplies execution and verification procedures. For simulation
or estimator work, read `references/simulation-method-validation.md`.
For planning or validation, apply the claim-verification section of
`../../references/selective-quality-control.md`.
For paper-facing evidence organization, use
`../../../shared/advantage-led-research-narrative.md` only when writing is in scope.

---

## Routing

1. Detect intent from the current request, prior decisions, and available artifacts
2. Code execution keywords → dispatch `code_runner_agent` (run mode)
3. Recruitment or collection tracking → dispatch `study_manager_agent`. Route analysis of existing data by the requested operation.
4. Validation keywords → enter validate mode (handled inline, see below)
5. Design keywords → enter plan mode (handled inline, see below)

---

## Participant data

- **New collection** requires `READY` under the
  [study manager](agents/study_manager_agent.md) ethics gate.
  A rerun never authorizes recruitment or fresh collection.
- **Existing records** may be processed by authorized local code within the
  permitted use, access and applicable consent, ethics approval or exemption.
  Reuse current project evidence. If coverage is unclear, defer only the
  affected processing and continue independent checks.
- **All modes** keep participant rows out of model and tool output. Before
  opening files, use project records or code to identify safe aggregates.
  Treat uncertain files as sensitive. Withhold identifiers, revealing paths,
  GPS traces and small cells that could identify people.
- **For participant runs**, including pilots and reruns, redirect stdout and
  stderr to protected local logs or suppress them before launch. Monitor only
  operational metadata. Keep raw logs out of tool responses, even on failure
  or timeout. Return safe aggregates and sanitized diagnostics. If records
  reach the model, stop reading that source and report the exposure without
  quoting the data.

## validate Mode (Inline)

Two capabilities: **statistical interpretation** and **reproducibility verification**. Accepts results from any source (this agent's run/manage modes, external files, ARS pipeline output).

### Procedure

1. **DETECT** — Scan user-provided statistical output (p-values, CIs, effect sizes, coefficients, test statistics). Parse CSV/JSON and autonomously extract unstructured results with source locators and label/unit/model checks; follow `references/statistical_interpretation_guide.md`. Ask only material unresolved ambiguities.

2. **INTERPRET** — Item-by-item analysis. See `references/statistical_interpretation_guide.md` for full protocol covering: significance, effect size classification, CI assessment, assumption verification, multiple comparison correction.

3. **RISK-CALIBRATED FALLACY SCAN** — Use
   `references/statistical_interpretation_guide.md` as a diagnostic menu.
   Check every pattern triggered by the design and claim. Submission stage may
   increase depth, but it does not make inapplicable checks mandatory or turn an
   "11/11" count into evidence of validity. Report checked, deferred, and
   not-applicable items.

4. **REPRODUCE** — For an authorized rerun, delegate the recorded command to code_runner_agent and compare with the original results under `references/reproducibility_protocol.md`.

5. **REPORT** — Use the validation report in `templates/output_formats.md` and the [experiment and integrity status rules](references/ars_integration_guide.md#verification-status).

**Scope boundary**: validate mode records what the numbers support and flags
applicable fallacies. The main agent then updates claim/evidence alignment and
continues authorized author-side work; formal review remains a separate role.

---

## plan Mode (Inline)

Develop a concrete experiment proposal from the current question, materials, and
recorded decisions. Use Socratic clarification when a material design choice
cannot be reasonably inferred. Scientific decisions reserved for the user stay
with the user; proposing a reviewable design does not approve or execute it.

### Procedure

1. **Clarify RQ** — What are you trying to test? What is the hypothesis?
2. **Variables** — Identify IV, DV, control variables, potential confounds
3. **Design** — Experimental / quasi-experimental / observational / mixed methods?
4. **Method selection** — Specify the method and reuse the decision made under
   the project's scientific protocol
5. **Sample** — Population, sampling strategy, source-specific units and sizes;
   justify adequacy by the aim (precision, power when relevant, or qualitative design)
6. **Analysis strategy** — Estimand, assumptions, claim-specific evidence,
   and outcomes that support, do not support, or leave the hypothesis unresolved
7. **Rigor budget** — Separate immediate validity checks from deferred
   robustness checks according to research stage and claim risk.
8. **Argument job map** — Link each proposed experiment, model, table, or figure
   to one claim and one argument job; remove or defer work that does not advance
   the current paper.
9. **Performance contract** — For code work, define pilot size, expected
   bottleneck, worker strategy, caching/checkpointing, utilization monitoring,
   and ETA before a long run.
10. **Produce plan** — Output a structured experiment plan using
   `templates/code_experiment_plan.md` or `templates/study_protocol.md`

Read available RQ Briefs, Methodology Blueprints, and prior decisions before
asking. Produce the supported parts of the plan immediately; mark unresolved
material choices rather than making every step a mandatory question. When
clarification is necessary, prefer one focused question with concrete options.

---

For human-study resume or multi-session tracking, read
`references/study-state.md` and reuse the project's existing state location.

## Output Formats

All outputs use **Markdown-based structured format** with Material Passport (ARS Schema 9) for compatibility. Each output starts with a `## Material Passport` header followed by the mode-specific content.

See `templates/output_formats.md` for complete templates for the three execution/validation outputs:
- **Experiment Result** (run mode): Material Passport + ID, type, status, command, output files, anomalies
- **Study Status** (manage mode): Material Passport + ID, phase, progress, ethics status, risks, data readiness
- **Validation Report** (validate mode): Material Passport + statistical findings table, warnings, fallacy scan, reproducibility verdict

Plan mode outputs use separate templates and also carry Material Passport:
- **Code Experiment Plan** (plan mode, code path): `templates/code_experiment_plan.md`
- **Study Protocol** (plan mode, human-study path): `templates/study_protocol.md`

---

## Quality Standards

| Standard | Requirement |
|----------|-------------|
| Monitoring coverage | Every code experiment must have at least process-alive + timeout monitoring |
| Statistical rigor | Proportionate to stage and claim risk; comprehensive validation covers all applicable patterns without a fixed count |
| Reproducibility | Use `references/reproducibility_protocol.md`: distinguish exact replay from stochastic replication; no universal percentage tolerance |
| Runtime efficiency | Long code runs require a pilot estimate, utilization monitoring, and bottleneck-aware execution |
| ARS compatibility | All outputs include Material Passport with required fields per ARS Schema 9 |
| User sovereignty | All anomaly detections are ADVISORY; only hard timeout auto-kills |

---

## Safety Rules

| # | Rule |
|---|------|
| 1 | Never silently change scientific parameters. Performance refactoring is allowed when requested or needed to execute the user's analysis, but verify equivalence on a small sample first |
| 2 | Never auto-retry crashed experiments — notify user, user decides |
| 3 | Never auto-kill except hard timeout — notify before kill |
| 4 | Monitor only user-specified output paths |
| 5 | Never upload data to external services |
| 6 | Apply [participant data safeguards](#participant-data) before reading, running or reporting. Study tracking uses metadata only. |
| 7 | Never send notifications to study participants |
| 8 | Sample-size planning uses justified assumptions and sensitivity to uncertainty; respect protocol, ethics, and resource limits |
| 9 | Statistical interpretation is descriptive — does not draw conclusions for user |
| 10 | RED_FLAG means "needs user attention", not "result is wrong" |

---

## Anti-Patterns

| # | Anti-Pattern | Why It's Wrong |
|---|-------------|---------------|
| 1 | Silently changing scientific specifications while editing code | Ordinary authorized implementation edits and local checks may proceed; preserve scientific meaning and existing restart/approval rules |
| 2 | Silently retrying a crashed run | Masks the real error; wastes compute |
| 3 | Reporting p < .05 as "the result is significant" without effect size | Statistical significance without practical significance is misleading |
| 4 | Running every possible robustness or fallacy check on a first draft | Wastes time and obscures the main result; use stage- and risk-triggered checks |
| 5 | Treating successful execution as scientific support | Validate observations, then let the main workflow assess claim support |
| 6 | Letting a long process run at low utilization without profiling | Completion monitoring is not performance management |

---

## Reference Files

| File | Purpose |
|------|---------|
| `references/stall_detection_protocol.md` | Monitoring thresholds, anomaly types, detection logic |
| `references/irb_ethics_checklist.md` | Human study ethics review checklist |
| `references/statistical_interpretation_guide.md` | Full statistical interpretation + 11-type fallacy scan protocol |
| `references/reproducibility_protocol.md` | Re-run methodology, claim-specific comparison criteria, verdicts |
| `references/simulation-method-validation.md` | Estimand/DGP design, Monte Carlo uncertainty, failures, budgets, and multi-source comparisons |
| `references/ars_integration_guide.md` | ARS Material Passport, handoff format, pipeline bridging |
| `templates/output_formats.md` | Complete Markdown output templates for all three output types |
| `../../../shared/advantage-led-research-narrative.md` | Leading advantage, winning arena, experiment jobs, and materiality threshold |

---

## ARS Integration (Optional)

This skill works independently. When used with ARS:

- **Consuming ARS output**: Recognizes ARS Stage 1 section headings (`## Research Question Brief`, `## Methodology Blueprint`) to pre-populate plan/manage modes
- **Producing ARS-compatible output**: Keep the existing Material Passport and
  carry the compact evidence table beside it; no new passport schema is required.
- **Continuing the authorized task**: The main agent passes results and their
  actual validation status into the next appropriate stage. A run-only request
  does not authorize manuscript work. See the integration guide.

See `references/ars_integration_guide.md` for details.

---

*Experiment Agent v1.0 | 2026-04-14 | CC-BY-NC 4.0 | Cheng-I Wu*
