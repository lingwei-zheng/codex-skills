#!/usr/bin/env python3
"""zotero: produce a literature_corpus passport from a Better BibTeX
Extension JSON export. Reads only local files; does not call the Zotero
Web API.

See design doc §5.3. Users who want a live-sync API-based variant are
expected to write their own adapter using this file as a starting point
(see overview.md extension-point guidance).

Usage:
  python scripts/adapters/zotero.py \
      --input <bbt_export.json> --passport <out.yaml> --rejection-log <out.yaml>
"""
from __future__ import annotations
import argparse
import json
import re
import sys
from pathlib import Path
from typing import NamedTuple

# Allow running as a script: ensure repo root is importable for
# `from scripts.adapters._common import ...`
_THIS = Path(__file__).resolve()
_REPO_ROOT = _THIS.parents[2]
if str(_REPO_ROOT) not in sys.path:
    sys.path.insert(0, str(_REPO_ROOT))

from scripts.adapters._common import (  # noqa: E402
    ISO_DATE,
    ensure_unique_citekey,
    publication_year,
    strip_doi,
    write_passport,
    write_rejection_log,
    now_iso,
)

ADAPTER_NAME = "zotero.py"
ADAPTER_VERSION = "1.0.0"

RE_YEAR = re.compile(r"\b((?:19|20)\d{2})\b")
RE_GROUP_SELECT = re.compile(r"zotero://select/groups/[1-9][0-9]*/items/([A-Z0-9]{8})")
RE_STRIP_HTML = re.compile(r"<[^>]+>")

# Design doc §410: date strings whose first token is a month or season name
# are ambiguous and must be rejected — the year may be in a non-standard position.
_SEASONAL_PREFIXES = re.compile(
    r"^\s*(?:"
    r"jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?"
    r"|jul(?:y)?|aug(?:ust)?|sep(?:tember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?"
    r"|spring|summer|fall|autumn|winter"
    r")\b",
    re.IGNORECASE,
)


class _AuthorsResult(NamedTuple):
    """Structured return from extract_authors — avoids leaking a sentinel into
    the type system while still conveying why the result is empty."""
    authors: list[dict] | None  # None = no valid authors
    had_blank_literal: bool     # True = a corporate-author entry had an empty name


def extract_authors(creators: list[dict]) -> _AuthorsResult:
    """Pull only author-type creators.

    Returns an _AuthorsResult whose ``authors`` field is:
    - A non-empty list when valid authors are found.
    - None otherwise (caller checks ``had_blank_literal`` to distinguish
      "no author-type creators at all" from "blank corporate name").
    """
    out: list[dict] = []
    had_blank_literal = False
    for c in creators or []:
        if c.get("creatorType") != "author":
            continue
        if c.get("name") is not None:  # institution / corporate author
            literal = c["name"].strip()
            if not literal:
                # blank name would produce {"literal": ""} which violates the schema
                had_blank_literal = True
                continue
            out.append({"literal": literal})
            continue
        family = (c.get("lastName") or "").strip()
        given = (c.get("firstName") or "").strip()
        if not family:
            continue
        entry: dict[str, str] = {"family": family}
        if given:
            entry["given"] = given
        out.append(entry)
    return _AuthorsResult(authors=out if out else None, had_blank_literal=had_blank_literal)


def extract_year(date_val: str | dict | None) -> int | None:
    """Extract a four-digit year from a date value.

    Accepts:
    - A plain string like "2024", "2024-03", "2024-03-15"
    - A CSL ``issued`` dict like ``{"date-parts": [[2023]]}``

    Returns None for seasonal / month-leading strings ("Spring 2024",
    "January 2024"), strings with no recognizable YYYY pattern, and
    malformed CSL dicts.
    """
    if not date_val:
        return None

    # CSL issued dict: {"date-parts": [[2023, ...]]}
    if isinstance(date_val, dict):
        parts = date_val.get("date-parts")
        if isinstance(parts, list) and parts and isinstance(parts[0], list) and parts[0]:
            year = parts[0][0]
            if isinstance(year, str) and not re.fullmatch(r"\d{4}", year.strip()):
                return None
            return publication_year(year)
        return None

    if not isinstance(date_val, str):
        return None
    date_str = date_val.strip()
    if ISO_DATE.fullmatch(date_str):
        return publication_year(date_str)

    # Reject seasonal / month-leading strings before the year regex fires,
    # since RE_YEAR.search() is unanchored and would accept "Spring 2024".
    if _SEASONAL_PREFIXES.match(date_str):
        return None

    # Only accept historical years at the start, never from a UTC offset.
    m = RE_YEAR.search(date_str) or re.match(r"^(?:c\.\s*)?(\d{4})\b", date_str)
    return publication_year(m.group(1)) if m else None


def _validate_item(item: dict) -> None:
    """Reject malformed fields per item before reading nested BBT metadata."""
    for field in ("citationKey", "key", "select", "title", "publicationTitle",
                  "proceedingsTitle", "bookTitle", "abstractNote"):
        if item.get(field) is not None and not isinstance(item[field], str):
            raise ValueError(f"{field} must be a string")
    if item.get("itemID") is not None and type(item["itemID"]) not in (int, str):
        raise ValueError("itemID must be an integer or string")
    for field, names in (
        ("creators", ("creatorType", "name", "lastName", "firstName")),
        ("tags", ("tag",)), ("notes", ("note",)),
    ):
        rows = item.get(field)
        if rows is None:
            continue
        if not isinstance(rows, list) or not all(isinstance(row, dict) for row in rows):
            raise ValueError(f"{field} must be a list of objects")
        for row in rows:
            for name in names:
                if row.get(name) is not None and not isinstance(row[name], str):
                    raise ValueError(f"{field}[].{name} must be a string")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--input", type=Path, required=True, help="BBT JSON export file")
    ap.add_argument("--passport", type=Path, required=True)
    ap.add_argument("--rejection-log", dest="rejection_log", type=Path, required=True)
    args = ap.parse_args()

    try:
        raw = args.input.read_text(encoding="utf-8-sig")
    except FileNotFoundError:
        print(f"ERROR: input not found: {args.input}", file=sys.stderr)
        return 1
    try:
        data = json.loads(raw)
    except json.JSONDecodeError as e:
        print(f"ERROR: input is not valid JSON: {e}", file=sys.stderr)
        return 1
    if isinstance(data, dict):
        data = data.get("items")
    if not isinstance(data, list):
        print("ERROR: expected a JSON array or a Better BibTeX object with an items array", file=sys.stderr)
        return 1

    entries: list[dict] = []
    rejected: list[dict] = []
    seen_keys: set[str] = set()

    for item in data:
        if not isinstance(item, dict):
            rejected.append({
                "source": "<unknown>", "reason": "invalid_field_format",
                "detail": "item must be an object", "raw": json.dumps(item),
            })
            continue
        item_id = str(item.get("itemID") or "").strip()
        source_key = item_id or str(item.get("citationKey") or "<unknown>")
        try:
            _validate_item(item)
            doi = strip_doi(item.get("DOI"))
        except ValueError as exc:
            rejected.append({
                "source": source_key, "reason": "invalid_field_format",
                "detail": str(exc), "raw": item,
            })
            continue
        citekey = (item.get("citationKey") or "").strip()
        zotero_key = (item.get("key") or "").strip()

        # Validate all required fields up front; collect every missing field name
        # so the rejection log gives the full picture in one entry.
        missing: list[str] = []

        if not citekey:
            missing.append("citation_key")

        title = (item.get("title") or "").strip()
        if not title:
            missing.append("title")

        authors_result = extract_authors(item.get("creators", []))
        if authors_result.authors is None:
            missing.append("authors")

        # `date` is read first; `issued` (CSL) is the fallback for BBT exports
        # that omit the Zotero `date` field in favour of the CSL form.
        date_val = item.get("date")
        if isinstance(date_val, str):
            date_val = date_val.strip()
        year = extract_year(date_val or item.get("issued"))
        if not year:
            missing.append("year")

        # A valid group URI carries the library ID. Never use another item's link.
        group = RE_GROUP_SELECT.fullmatch((item.get("select") or "").strip())
        if group and zotero_key and group.group(1) != zotero_key:
            group = None
        if not group and not zotero_key and not item_id:
            missing.append("source_pointer")

        if missing:
            # Preserve backward-compatible reason strings for the single-field
            # cases that existing callers already test against.
            if missing == ["authors"] and not authors_result.had_blank_literal:
                reason = "authors_unparseable"
            elif missing == ["year"]:
                reason = "year_unparseable"
            else:
                reason = "missing_required_field"
            rejected.append({
                "source": source_key,
                "reason": reason,
                "raw": item,
                "missing_fields": missing,
            })
            continue

        # Both branches below are only reached when missing is empty, so all
        # required fields are guaranteed valid at this point.
        final_key = ensure_unique_citekey(citekey, seen_keys)

        source_pointer = group.group() if group else f"zotero://select/items/0_{zotero_key or item_id}"

        venue = (
            item.get("publicationTitle")
            or item.get("proceedingsTitle")
            or item.get("bookTitle")
            or None
        )

        entry: dict = {
            "citation_key": final_key,
            "title": title,
            "authors": authors_result.authors,
            "year": year,
            "source_pointer": source_pointer,
            "obtained_via": "zotero-bbt-export",
            "obtained_at": now_iso(),
            "adapter_name": ADAPTER_NAME,
            "adapter_version": ADAPTER_VERSION,
        }
        if venue:
            entry["venue"] = venue
        if doi:
            entry["doi"] = doi
        tags = [t["tag"] for t in item.get("tags") or [] if t.get("tag")]
        if tags:
            entry["tags"] = tags
        abstract = item.get("abstractNote")
        if abstract:
            entry["abstract"] = abstract
        notes = item.get("notes") or []
        if notes:
            plain = "\n\n".join(
                RE_STRIP_HTML.sub("", n.get("note", ""))
                for n in notes
                if n.get("note")
            )
            if plain.strip():
                entry["user_notes"] = plain

        entries.append(entry)

    write_passport(args.passport, entries)
    # input_source is intentionally omitted: it is a machine-dependent absolute
    # path that would make the golden fixture non-portable. The rejection log
    # schema marks input_source as optional precisely for this use case.
    write_rejection_log(
        args.rejection_log,
        adapter_name=ADAPTER_NAME,
        adapter_version=ADAPTER_VERSION,
        rejected=rejected,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
