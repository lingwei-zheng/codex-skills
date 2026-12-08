# Codex Skills Sync

This repository stores user-installed Codex skills for syncing across machines.

## Use On A New Machine

Clone this repository anywhere convenient, then run the platform installer to copy the managed skills into `~/.codex/skills`.

```bash
git clone <repo-url>
cd codex-skills
./install-mac.sh
```

On Windows PowerShell:

```powershell
git clone <repo-url>
cd codex-skills
.\install-windows.ps1
```

Notes:

- The Mac installer skips `docx` because Codex already provides the built-in `Documents` capability there.
- The Windows installer keeps `docx` available from this repository.
- Both installers copy top-level skills, supported `nora/skills/*` sub-skills, and `shared/` into `~/.codex/skills` when run from a separate clone.
- In-place runs use the existing skill layout within `~/.codex/skills`.
- Restart Codex after installation so it reloads the updated skills.

## Antigravity Sync (Optional)

Add `--with-antigravity` to the platform installer, or configure Antigravity on its own with the standalone script.

| Platform or mode | Command |
| --- | --- |
| macOS | `./install-mac.sh --with-antigravity` |
| Windows PowerShell | `.\install-windows.ps1 --with-antigravity` |
| Standalone | `python3 scripts/install_antigravity.py` |

- `~/.gemini/config/skills.json` registers the absolute path to `~/.codex/skills` (or `$CODEX_HOME/skills`) with exclusions for heavy-execution skills from [`antigravity/skills-exclude.json`](antigravity/skills-exclude.json).
- `~/.gemini/config/plugins/codex-migrated/` contains the `zotero` skill and `rules/codex.md`, generated from [`shared/global-agent-instructions.md`](shared/global-agent-instructions.md).
- `~/.gemini/GEMINI.md` gets a marked research and approval adaptation block alongside existing content.

Use `--gemini-dir PATH` or `GEMINI_HOME` to choose a different configuration root. Install the MCP server and hooks using `codex-castor` on each machine and keep their configuration outside this repository.

## Routine Sync

Research methodology is project-owned. Place `SCIENTIFIC_EXPLORATION_PROTOCOL.md`
in each research project and reference it from that project's `AGENTS.md`.
Research skills supply task-specific procedures and preserve applicable approval,
integrity and verification requirements; they do not bundle a fallback exploration
policy or install/overwrite the project's protocol.

The portable global agent instructions are versioned in
[`shared/global-agent-instructions.md`](shared/global-agent-instructions.md).
To carry them to another machine, merge that file into `$CODEX_HOME/AGENTS.md`
(normally `~/.codex/AGENTS.md`), preserving any machine-specific rules. The skill
installers do not overwrite global instructions or project-local `AGENTS.md` files.

After changing skills on one machine:

```bash
cd /path/to/codex-skills
git status
git add <changed-skill>
git commit -m "Update Codex skills"
git push
```

On another machine:

```bash
cd /path/to/codex-skills
git pull
./install-mac.sh
```

## Policy

- Do not commit `.system/`; Codex manages system skills.
- Do not commit runtime outputs such as `output/`, `handoff.json`, `.checkpoints/`, or logs.
- Do not commit real API keys or machine-local config.
- Keep project-specific NORA outputs in project workspaces, not in the installed skill folder.
