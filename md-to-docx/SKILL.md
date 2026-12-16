---
name: md-to-docx
description: Export or rebuild a Markdown-first manuscript as Word while preserving Pandoc citations, images, tables, and TeX equations.
---

# Markdown to Word

1. Use the [paper review and submission workflow](references/paper-review-and-submission.md) to select the English manuscript and supplement outputs.
2. Read `.codex/project.yaml` when present. Resolve the manuscript, bibliography, Word reference, and Lua filter using the [renderer workflow](references/workflow.md).
3. Run [the renderer](scripts/build_md_to_docx.ps1) for each input. Review preflight messages for malformed math, missing images, and HTML tables.
4. Verify the export in modern Word compatibility mode (`compatibilityMode=15`). Check that formulas are editable OMML and that Unicode minus signs (`−`, U+2212) survive any Word re-save.

## Minimal academic format

- Use 12 pt Times New Roman with uniform 1.5 line spacing, including captions, table titles and notes, and hanging-indent references. Justify body text and references. Left-align section headings, captions, table titles, and notes.
- Use a centered bold title and direct heading formatting. Use bold at the first level, bold italic at the second, and italic at deeper levels. Keep conventional front and back matter unnumbered.
- Center borderless captioned figures at full printable width (6.5 in on Letter), subject to the page height and any explicit image dimensions. Retain figure scale across page breaks.
- Use plain blank paragraphs without pagination flags or black-dot formatting marks. Keep captions and notes adjacent to their displays. Start `1. Introduction` on page 2 when preceded by the Abstract, and place three plain blank lines before subsequent major sections.
- Use the bundled `assets/default_reference.docx` by default. Select `assets/legacy_thesis_reference.docx` explicitly for thesis formatting.

Use Pandoc Markdown for images and tables, `$...$` for inline math, and `$$...$$` for display math. Review suspicious letter–letter en dashes in context. Use hyphens for compound words and en dashes for ranges.
