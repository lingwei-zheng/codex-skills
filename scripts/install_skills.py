#!/usr/bin/env python3
"""Install synced Codex skills from this repository into ~/.codex/skills."""

from __future__ import annotations

import argparse
import os
import shutil
import sys
from pathlib import Path


PLATFORM_EXCLUDES = {
    "macos": {"docx"},
    "windows": set(),
}

EXCLUDED_PATH_PARTS = {"adapters", "antigravity", ".system"}


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Install synced skills from this repository into CODEX_HOME/skills."
    )
    parser.add_argument(
        "--platform",
        choices=sorted(PLATFORM_EXCLUDES),
        required=True,
        help="Target platform profile.",
    )
    parser.add_argument(
        "--source-root",
        type=Path,
        default=Path(__file__).resolve().parents[1],
        help="Path to the skills sync repository root.",
    )
    parser.add_argument(
        "--codex-home",
        type=Path,
        default=Path(os.environ.get("CODEX_HOME", "~/.codex")).expanduser(),
        help="Codex home directory. Defaults to $CODEX_HOME or ~/.codex.",
    )
    parser.add_argument(
        "--with-antigravity",
        action="store_true",
        help="Also configure Antigravity skills.json, codex-migrated plugin, and GEMINI.md adaptation.",
    )
    parser.add_argument(
        "--gemini-dir",
        type=Path,
        default=Path(os.environ.get("GEMINI_HOME", "~/.gemini")).expanduser(),
        help="Antigravity/Gemini config root. Defaults to $GEMINI_HOME or ~/.gemini.",
    )
    return parser.parse_args()


def should_skip_path(skill_dir: Path, source_root: Path) -> bool:
    relative_parts = skill_dir.relative_to(source_root).parts
    return any(part in EXCLUDED_PATH_PARTS for part in relative_parts)


def discover_skills(source_root: Path) -> dict[str, Path]:
    discovered: dict[str, Path] = {}
    duplicates: dict[str, list[Path]] = {}

    for skill_md in sorted(source_root.rglob("SKILL.md")):
        skill_dir = skill_md.parent

        if ".git" in skill_dir.parts or should_skip_path(skill_dir, source_root):
            continue

        skill_name = skill_dir.name
        if skill_name in discovered:
            duplicates.setdefault(skill_name, [discovered[skill_name]]).append(skill_dir)
            continue

        discovered[skill_name] = skill_dir

    if duplicates:
        lines = ["Duplicate skill names found:"]
        for name, paths in sorted(duplicates.items()):
            lines.append(f"- {name}:")
            for path in paths:
                lines.append(f"  - {path}")
        raise SystemExit("\n".join(lines))

    return discovered


def same_path(a: Path, b: Path) -> bool:
    return os.path.normcase(str(a.resolve())) == os.path.normcase(str(b.resolve()))


def sync_skill(src: Path, dest: Path) -> None:
    if same_path(src, dest):
        print(f"In-place {src.name} ({dest})")
        return
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(src, dest)
    print(f"Installed {src.name} -> {dest}")


def main() -> int:
    args = parse_args()
    source_root = args.source_root.expanduser().resolve()
    codex_home = args.codex_home.expanduser().resolve()
    skills_root = codex_home / "skills"
    in_place = same_path(source_root, skills_root)
    skills_root.mkdir(parents=True, exist_ok=True)

    discovered = discover_skills(source_root)
    excludes = PLATFORM_EXCLUDES[args.platform]
    installed: list[str] = []
    removed: list[str] = []

    for skill_name, src_dir in sorted(discovered.items()):
        # Flattening nested skills in place would duplicate them on the next run.
        dest_dir = src_dir if in_place else skills_root / skill_name
        if skill_name in excludes:
            if dest_dir.exists() and not same_path(src_dir, dest_dir):
                shutil.rmtree(dest_dir)
                removed.append(skill_name)
            print(f"Skipped {skill_name} for {args.platform}")
            continue

        sync_skill(src_dir, dest_dir)
        installed.append(skill_name)

    shared_src = source_root / "shared"
    shared_dest = skills_root / "shared"
    if shared_src.is_dir():
        if same_path(shared_src, shared_dest):
            print(f"In-place shared -> {shared_dest}")
        else:
            if shared_dest.exists():
                shutil.rmtree(shared_dest)
            shutil.copytree(shared_src, shared_dest)
            print(f"Synced shared -> {shared_dest}")

    if args.with_antigravity:
        scripts_dir = str(Path(__file__).resolve().parent)
        if scripts_dir not in sys.path:
            sys.path.insert(0, scripts_dir)
        from install_antigravity import install_antigravity

        install_antigravity(source_root=source_root, codex_home=codex_home, gemini_dir=args.gemini_dir)

    if removed:
        print("")
        print("Removed excluded skills:")
        for name in removed:
            print(f"- {name}")

    print("")
    print(f"Done. Synced {len(installed)} skills into {skills_root}")
    print("Restart Codex to pick up new skills.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
