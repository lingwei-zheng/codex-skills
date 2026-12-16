---
name: skill-optimizer
description: Audit or refactor existing skills for precise selection, concise instructions, reliable scripts and verifiable outputs.
---

# Skill Optimizer

1. Check current changes, callers, entrypoints, invocation policies and relevant
   tests. Establish a baseline on the same cases you will use after editing.
2. Parse frontmatter and any UI metadata as YAML. Check a request that should
   select the skill and a similar one that should skip it. Check the name on
   its own when descriptions are absent from the initial list.
3. Keep the task, required inputs, decision boundaries and completion checks
   in the entrypoint. Link conditional detail where it is needed. Preserve
   project conventions, explicit approvals and user edits. Change one concern
   at a time. Retain required release, attribution and setup files.
4. For executable helpers follow the [script contract](references/script-contract.md).
   Run relevant deterministic tests with isolated fixtures before and after
   changes. Avoid live writes during validation.
5. Run `python scripts/audit_skill.py <skill-dir>` after material edits. Use
   `--all` for a collection, `--profile compat` for ecosystem variants. Separate
   structural failures from [local preferences](references/repo_profile.md)
   such as file size. Review flagged files and dependencies before removal.

Deliver the edits or patch, where each rule lives, checks performed and remaining
limitations. Distinguish static checks from observed model behavior.
