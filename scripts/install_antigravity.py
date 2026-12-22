#!/usr/bin/env python3
"""Configure Antigravity to use the synced Codex skills and rules."""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import sys
from pathlib import Path


START_MARKER = "<!-- research-codex-adaptation:start -->"
END_MARKER = "<!-- research-codex-adaptation:end -->"


def _matches_skills_path(path: str, skills_dir: Path) -> bool:
    target = os.path.normcase(str(skills_dir))
    if os.path.normcase(path) in (target, os.path.normcase("~/.codex/skills")):
        return True
    try:
        return os.path.normcase(str(Path(path).expanduser().resolve())) == target
    except (OSError, RuntimeError, ValueError):
        return False


def _updated_skills_json(config_path: Path, skills_dir: Path, exclude: list[str]) -> str:
    config = json.loads(config_path.read_text(encoding="utf-8-sig")) if config_path.exists() else {}
    entries = config.setdefault("entries", [])
    managed_entry = {"path": str(skills_dir), "exclude": exclude}
    found = False
    for index, entry in enumerate(entries):
        path = entry.get("path") if isinstance(entry, dict) else None
        if isinstance(path, str) and _matches_skills_path(path, skills_dir):
            entries[index] = managed_entry
            found = True
    if not found:
        entries.append(managed_entry)
    return json.dumps(config, ensure_ascii=False, indent=2) + "\n"


def _merge_adaptation(existing: str, body: str) -> str:
    block = f"{START_MARKER}\n{body}\n{END_MARKER}"
    start = existing.find(START_MARKER)
    end = existing.find(END_MARKER)
    if start != -1 or end != -1:
        if existing.count(START_MARKER) != 1 or existing.count(END_MARKER) != 1 or end < start:
            raise ValueError("GEMINI.md has malformed research-codex-adaptation markers")
        return existing[:start] + block + existing[end + len(END_MARKER):]

    # Match complete lines while keeping the original bytes around the section.
    pattern = r"[ \t]*(?:\r\n|\r|\n)".join(
        re.escape(line.rstrip(" \t")) for line in body.split("\n")
    )
    unmarked = re.search(
        r"(?:\A|(?<=[\r\n])|(?<=\A\ufeff))" + pattern + r"[ \t]*(?=[\r\n]|\Z)", existing
    )
    if unmarked:
        return existing[:unmarked.start()] + block + existing[unmarked.end():]

    return f"{existing}\n\n{block}\n" if existing else f"{block}\n"


def install_antigravity(
    source_root: Path, codex_home: Path, gemini_dir: Path, dry_run: bool = False
) -> None:
    template_root = source_root.expanduser().resolve() / "antigravity"
    skills_dir = codex_home.expanduser().resolve() / "skills"
    gemini_dir = gemini_dir.expanduser().resolve()

    config_dir = gemini_dir / "config"
    skills_path = config_dir / "skills.json"
    exclude = json.loads((template_root / "skills-exclude.json").read_text(encoding="utf-8"))["exclude"]
    skills_json = _updated_skills_json(skills_path, skills_dir, exclude)

    plugin_source = template_root / "plugins" / "codex-migrated"
    plugin_dest = config_dir / "plugins" / "codex-migrated"
    zotero_dest = plugin_dest / "skills" / "zotero"
    rules_path = plugin_dest / "rules" / "codex.md"
    instructions = (template_root.parent / "shared" / "global-agent-instructions.md").read_text(encoding="utf-8")
    rules = f"---\ntrigger: always_on\n---\n\n{instructions.strip()}\n"

    gemini_path = gemini_dir / "GEMINI.md"
    existing = gemini_path.read_bytes().decode("utf-8") if gemini_path.exists() else ""
    adaptation = (template_root / "gemini-adaptation.md").read_text(encoding="utf-8")
    body = re.sub(r"\A(?:[ \t]*\n)+|(?:\n[ \t]*)+\Z", "", adaptation)
    gemini_md = _merge_adaptation(existing, body)

    if dry_run:
        print(f"Would register {skills_dir} in {skills_path}")
        print(f"Would install the codex-migrated plugin, Zotero skill, and generated rules in {plugin_dest}")
        print(f"Would merge the research adaptation into {gemini_path}")
        return

    rules_path.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(plugin_source / "plugin.json", plugin_dest / "plugin.json")
    if zotero_dest.is_symlink() or zotero_dest.is_file():
        zotero_dest.unlink()
    elif zotero_dest.exists():
        shutil.rmtree(zotero_dest)
    shutil.copytree(
        plugin_source / "skills" / "zotero",
        zotero_dest,
        ignore=shutil.ignore_patterns("__pycache__", "*.pyc", ".pytest_cache"),
    )
    rules_path.write_bytes(rules.encode("utf-8"))
    skills_path.write_bytes(skills_json.encode("utf-8"))
    gemini_path.write_bytes(gemini_md.encode("utf-8"))

    print(f"Registered {skills_dir} in {skills_path}")
    print(f"Installed the codex-migrated plugin in {plugin_dest}")
    print(f"Merged the research adaptation into {gemini_path}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument(
        "--codex-home", type=Path, default=Path(os.environ.get("CODEX_HOME", "~/.codex")).expanduser()
    )
    parser.add_argument(
        "--gemini-dir", type=Path, default=Path(os.environ.get("GEMINI_HOME", "~/.gemini")).expanduser()
    )
    parser.add_argument("--dry-run", action="store_true", help="Report changes without writing files.")
    args = parser.parse_args(argv)
    install_antigravity(args.source_root, args.codex_home, args.gemini_dir, dry_run=args.dry_run)
    return 0


if __name__ == "__main__":
    sys.exit(main())
