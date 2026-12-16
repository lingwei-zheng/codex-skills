# Markdown to Word Renderer

Use [the paper review and submission workflow](paper-review-and-submission.md) to select manuscript inputs and output paths. The [renderer](../scripts/build_md_to_docx.ps1) exports one Markdown file at a time.

```powershell
powershell -ExecutionPolicy Bypass -File 'path\to\md-to-docx\scripts\build_md_to_docx.ps1' `
  -WorkspaceRoot 'path\to\project' `
  -SourcePath 'paper\manuscript.md' `
  -OutputPath 'paper\manuscript.en.docx'
```

## Path resolution

The renderer discovers the project root from the nearest `.codex/project.yaml` unless `-WorkspaceRoot` is supplied. Explicit paths override project settings, and relative paths resolve from the workspace root. The optional YAML keys under `paths.manuscript` are `current_pandoc_manuscript` (with `source_of_truth` as its fallback), `reference_docx`, `bibliography`, and `docx_blank_line_filter`.

The bundled Word reference and Lua filter are `assets/default_reference.docx` and `assets/docx_blank_lines.lua`. Set `-ReferenceDocPath` or `reference_docx` to `legacy_thesis_reference.docx` to use the thesis layout. All exports receive three-line table borders and `compatibilityMode=15`. Other references also receive minimal academic layout normalization. Without `-OutputPath`, the renderer writes `output/submission/docx/<source-basename>.docx`. Pandoc can export without an external bibliography.

## Preflight and layout

- Write math as `$...$` or `$$...$$`. Preflight normalizes fenced math, removes nested code backticks and empty TeX scripts, and reports remaining issues. It resolves image paths, converts HTML image tags, attempts EMF/WMF conversion, and warns about HTML tables and merged cells.
- Use Word Letter pages with 1 in margins and 12 pt Times New Roman. Apply uniform 1.5 line spacing to headings, prose, lists, equations, table cells, captions, table titles, figure/table notes, and references. Justify prose, lists, and references. Apply a 0.5 in hanging indent to references. Left-align headings, captions, table titles, and notes. Keep explicit table cell alignment and default other cells to left.
- Use a centered bold title and left-aligned headings with direct formatting. First-level headings are bold, second-level headings are bold italic, and deeper headings are italic. Preserve supplied section numbering and leave conventional front and back matter unnumbered.
- Center standalone figures and use the full printable width for captioned figures (6.5 in on Letter with 1 in margins), subject to the printable height. Preserve explicit image width or height. Keep images free of outlines and retain their scale across page breaks. Use one visible caption and retain image alternative text.
- Insert one plain blank paragraph between prose blocks, around displays, and before subsections. Keep figure and table groups, consecutive list items, and consecutive references together without blank paragraphs within each group. Use plain blank paragraphs without pagination flags or black-dot formatting marks. Start `1. Introduction` on page 2 when the Abstract precedes it. Use three plain blank paragraphs before subsequent major sections and zero immediately before a forced page break.

## Output checks

Open the DOCX in Word and inspect section starts, visible captions, table borders, and formula rendering. Confirm that `word/settings.xml` sets `compatibilityMode=15` and that equations are editable OMML. If Word is holding the output open, close it before rebuilding.

Check Unicode minus signs (`−`, U+2212) in negative values and subtraction after any Word re-save. If Word substitutes a hyphen, restore the minus sign in the Markdown source and regenerate the affected output. Use hyphens in compounds and en dashes in ranges. Review suspicious letter–letter en dash matches in context, including reference titles and fixed terms.
