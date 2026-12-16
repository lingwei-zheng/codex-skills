---
name: zotero
description: Use the local Zotero Desktop helper for library queries, BibTeX export, draft citations, requested full text or authorized imports. Skip when supplied references suffice.
---

# Zotero

Run `python scripts/zotero.py <command>` from this skill directory (Python 3,
standard library). Use `<command> --help` for options and
[local API routes](references/local-api-routes.md) for endpoint details.

## Choose the operation

Start with `status --json`. Check the service needed for this task. The local
API and Connector use separate routes on `127.0.0.1:23119`. If setup is needed,
obtain permission for settings changes or restarts unless already authorized.
The Windows restart helper forcibly closes Zotero. Prefer a normal restart
and recheck status. Never force-close it for a search.

- **Read the library** with `inventory`, `collections`, `tags` or
  `search "keywords" --with-bibtex-keys --json`. Retrieve `children`, attachment
  `file-url` or indexed `fulltext` only on request.
- **Write local files** only within the requested scope. Check the destination
  before `export-bibtex --out references.bib` or `sync-bib`, which can replace
  an existing bibliography. For a draft, verify the work and insertion point.
  Use `cite --item-key KEY --markdown paper.md --bib references.bib --marker '<cite>'`
  (or `--tex paper.tex`). Omitting the marker appends a citation. Verify both
  files and the key after writing.
- **Import records** via the Connector. Check `selected-target --json` and the
  exact source against the requested destination. Reuse explicit authorization
  for that import or confirm before writing. Run `import-bibtex --file FILE --yes`
  or `import-ris --file FILE --yes`. If the result is uncertain, check the
  destination before retrying to avoid duplicates.

## Output standards

- For inventory/search, return title, creators, year, Zotero item key, and BibTeX key when available.
- Explain the two-key distinction when relevant: Zotero item keys like `PXW99EKT` are not the same as exported BibTeX keys like `vaswani_attention_2023`.
- For `.bib` export, return the absolute output path and entry count.
- For draft citation insertion, report the edited file, inserted citation key, and updated `.bib` path.
- For blockers, name the exact gate: Zotero app missing, local API disabled, port closed, connector unavailable, no matching item, or write not confirmed.
