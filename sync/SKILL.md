---
name: sync
description: Resume a research or paper project from files, initialize a minimal workspace, or leave a cross-device handoff without relying on shared chat history.
---

# Sync

Maintain continuity from Git, active configuration, current results/validation
and existing project documents. Do not assume conversation history transfers.

## Initialize Only What Is Needed

Use the canonical [project tree](references/research-project-tree.md) for
`minimal-paper`. Initialize `analysis/`, `results/` and `paper/`, including the
three [governance documents](references/minimal-paper-project.md) under `paper/`.
Create `data/`, `slides/` and on-demand subdirectories only when needed.

Respect existing conventions and raw data. Read legacy TODO/HANDOFF/logs for
continuity. Use an expanded structure only when an existing project needs it or
the user requests it. Use `.codex/project.yaml` solely as a path index, and
create it only when Word export, a journal reference or non-standard paths need it.

## Resume

Read Git status/recent commits, README, active configuration/scripts, declared
governance documents, then current results/validation/run registries. Use the
path map if present. Identify the source-of-truth files.

Recover the current task, last validated result, claim/evidence versions,
writing boundaries, current decisions, blockers and next authorized step.
Resolve superseded decisions into the active specification; retain necessary
history in existing records. Carry only history needed for the next decision
or required reporting into the handoff, without replaying editorial corrections.
Reconcile stale configurations/results before reusing claims. When deciding
readiness or the next scientific action, read the project-root
`SCIENTIFIC_EXPLORATION_PROTOCOL.md` under project `AGENTS.md` and restore
recorded decisions, branch limits and resource bounds. There is no bundled
methodology fallback: report a missing protocol and defer only dependent
scientific decisions. File-state recovery can continue. Preserve integrity and
approval gates.

## End a Work Block

Keep generated outputs in `results/`. Run the project validation command when
available and record the current verdict in `results/validation.md` and/or
`results/validation.json`. Update only documents affected by material changes.
Preserve the project's language and terminology, keep active commands in
`README.md`, and update the path index only when paths change.
Use `results/archive/` on request or for a reproducible submission checkpoint
and `paper/review/rounds/` for preserved review rounds. Follow the
[naming and archiving protocol](references/naming-and-archiving.md).

## Preservation and References

Raw source data is immutable. Do not hand-edit generated registries/private
schemas. Preserve checkpoints, figure-workflow folders and skill-owned archives.
A second active analysis route must update the entry point/governance documents.

- [Project YAML template](references/project-yaml-template.yaml) for the optional path index.
- [Archived run README template](references/archived-run-readme-template.md) for archive provenance.
- [Analysis log](references/analysis-log-template.md) and [manuscript log](references/manuscript-log-template.md)
  templates for existing legacy expanded profiles only.

Deliver the initialized structure, reconstructed state or concise handoff the
user requested, identifying source files and validation status. Recommend a
machine split only when device capabilities affect the next action.
