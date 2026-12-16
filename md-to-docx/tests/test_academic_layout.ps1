$ErrorActionPreference = 'Stop'

$skillRoot = Split-Path $PSScriptRoot -Parent
$buildScript = Join-Path $skillRoot 'scripts\build_md_to_docx.ps1'
$w = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
$tempRoot = [IO.Path]::GetFullPath($env:TEMP)
$tmp = Join-Path $tempRoot ('md_to_docx_layout_test_' + [guid]::NewGuid().ToString('N'))

function Assert-Layout {
  param([bool]$Condition, [string]$Message)
  if (!$Condition) { throw $Message }
}

function Read-WordPart {
  param([string]$File, [string]$Part)

  $package = [IO.Compression.ZipFile]::OpenRead($File)
  try {
    $entry = $package.GetEntry("word/$Part.xml")
    Assert-Layout ($null -ne $entry) "Missing OOXML package part: $Part."
    $reader = [IO.StreamReader]::new($entry.Open())
    try { return [xml]$reader.ReadToEnd() } finally { $reader.Dispose() }
  } finally {
    $package.Dispose()
  }
}

function New-WordNamespaces {
  param($Xml)

  $namespaces = [Xml.XmlNamespaceManager]::new($Xml.NameTable)
  $namespaces.AddNamespace('w', $w)
  $namespaces.AddNamespace('m', 'http://schemas.openxmlformats.org/officeDocument/2006/math')
  $namespaces.AddNamespace('wp', 'http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing')
  $namespaces.AddNamespace('pic', 'http://schemas.openxmlformats.org/drawingml/2006/picture')
  $namespaces.AddNamespace('a', 'http://schemas.openxmlformats.org/drawingml/2006/main')
  return ,$namespaces
}

function Render-Manuscript {
  param([string]$Source, [string]$Output, [string]$Reference)

  $options = @{
    WorkspaceRoot = $tmp
    SourcePath = $Source
    OutputPath = $Output
  }
  if ($Reference) { $options.ReferenceDocPath = $Reference }
  & $buildScript @options
  Assert-Layout (Test-Path -LiteralPath $Output) "Renderer failed to create $Output."
}

function Get-Text {
  param($Paragraph)
  return -join ($Paragraph.SelectNodes('.//w:t', $ns) | ForEach-Object InnerText)
}

function Get-BodyParagraph {
  param([string]$Text)

  $paragraphs = @($document.SelectNodes('/w:document/w:body/w:p', $ns) | Where-Object { (Get-Text $_) -ceq $Text })
  Assert-Layout ($paragraphs.Count -eq 1) "Expected one paragraph with text '$Text'. Found $($paragraphs.Count)."
  return $paragraphs[0]
}

function Assert-ParagraphLayout {
  param($Paragraph, [string]$Alignment, [string]$Name)

  $spacing = $Paragraph.SelectSingleNode('w:pPr/w:spacing[@w:before="0" and @w:after="0" and @w:line="360" and @w:lineRule="auto"]', $ns)
  $justification = $Paragraph.SelectSingleNode("w:pPr/w:jc[@w:val='$Alignment']", $ns)
  $size = $Paragraph.SelectSingleNode('w:pPr/w:rPr[w:sz/@w:val="24" and w:szCs/@w:val="24"]', $ns)
  Assert-Layout ($spacing -and $justification -and $size) "Incorrect paragraph spacing, alignment, or size for '$Name'."
}

function Assert-NoPagination {
  param($Paragraph)

  $bad = $Paragraph.SelectSingleNode('w:pPr/*[self::w:keepNext or self::w:keepLines or self::w:pageBreakBefore or self::w:outlineLvl or self::w:suppressLineNumbers]', $ns)
  Assert-Layout (!$bad) "Unexpected pagination flag on '$((Get-Text $Paragraph))'."
}

function Count-PrecedingBlanks {
  param($Paragraph)

  $count = 0
  $cursor = $Paragraph.PreviousSibling
  while ($cursor -and $cursor.LocalName -eq 'p' -and $cursor.SelectSingleNode('w:pPr[count(*)=2 and w:spacing and w:rPr]', $ns) -and $cursor.ChildNodes.Count -eq 1) {
    $count += 1
    $cursor = $cursor.PreviousSibling
  }
  return $count
}

function New-TestPng {
  param([string]$Path, [int]$Width, [int]$Height)

  $bitmap = [Drawing.Bitmap]::new($Width, $Height)
  try {
    $bitmap.SetResolution(96, 96)
    $bitmap.Save($Path, [Drawing.Imaging.ImageFormat]::Png)
  } finally {
    $bitmap.Dispose()
  }
}

try {
  New-Item -ItemType Directory -Path $tmp | Out-Null
  Add-Type -AssemblyName System.Drawing
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  New-TestPng (Join-Path $tmp 'fig1.png') 400 200
  New-TestPng (Join-Path $tmp 'tall image.png') 100 300

  $source = Join-Path $tmp 'manuscript.md'
  $output = Join-Path $tmp 'manuscript.docx'
  @'
# Academic layout test

## Abstract

A concise abstract.

## Keywords

Word layout and reproducibility.

## 1. Introduction

This paragraph introduces the manuscript.

![Figure 1. Sample caption.](fig1.png)

**Figure 1. Sample caption.**

**a,** Panel description.

Note: Figure note.

An ordinary paragraph after the figure group.

**Table 1. Sample table.**

| Group | Estimate |
|-------|---------:|
| First |    −0.12 |
| Other |     0.05 |

The values are estimated coefficients.

Source: Sample data.

Adding age group is the next comparison.

## 2. Methods

### 2.1. Study Area

A study area paragraph.

- First item
- Second item

$$
x = a - b
$$

![Fixed-width description](fig1.png "Original tooltip"){width=2in}

**Figure 2. Fixed-width image.**

<img src="fig1.png" alt="Fixed-height description" style="height: 1in;">

**Figure 3. Fixed-height image.**

![Implicit caption for the tall image](<tall image.png>)

![](fig1.png)

## Declarations

There are no competing interests.

## References

Author A. First reference.

Author B. Second reference.
'@ | Set-Content -LiteralPath $source -Encoding UTF8

  Render-Manuscript $source $output
  Render-Manuscript $source $output

  $styles = Read-WordPart $output 'styles'
  $ns = New-WordNamespaces $styles
  $fontPredicate = 'w:rFonts[@w:ascii="Times New Roman" and @w:hAnsi="Times New Roman" and @w:cs="Times New Roman"] and w:sz/@w:val="24" and w:szCs/@w:val="24"'
  $normal = $styles.SelectSingleNode('/w:styles/w:style[@w:styleId="a" and @w:default="1" and w:name/@w:val="Normal"]', $ns)
  Assert-Layout ($null -ne $normal) 'The default Normal style is missing.'
  Assert-Layout ($null -ne $normal.SelectSingleNode("w:rPr[$fontPredicate]", $ns)) 'The Normal style font or size was altered.'
  Assert-Layout ($null -ne $normal.SelectSingleNode('w:pPr[w:spacing/@w:line="360" and w:jc/@w:val="both"]', $ns)) 'The Normal style must be justified with 1.5 spacing.'
  Assert-Layout ($null -ne $styles.SelectSingleNode("w:styles/w:docDefaults/w:rPrDefault/w:rPr[$fontPredicate]", $ns)) 'Document run defaults must use 12 pt Times New Roman.'
  Assert-Layout ($null -ne $styles.SelectSingleNode('w:styles/w:docDefaults/w:pPrDefault/w:pPr/w:spacing[@w:line="360"]', $ns)) 'Document paragraph defaults must use 1.5 spacing.'

  $document = Read-WordPart $output 'document'
  $ns = New-WordNamespaces $document
  $outOfOrder = @(
    '//w:pPr/w:spacing[following-sibling::w:keepNext or following-sibling::w:pageBreakBefore or preceding-sibling::w:jc]'
    '//w:pPr/w:rPr[following-sibling::w:spacing or following-sibling::w:jc or following-sibling::w:ind]'
    '//w:rPr/w:sz[following-sibling::w:rFonts or following-sibling::w:b or following-sibling::w:i or preceding-sibling::w:szCs]'
    '//w:tblPr/w:tblBorders[following-sibling::w:jc or preceding-sibling::w:tblLook]'
    '//w:tr/w:trPr[preceding-sibling::w:tc or following-sibling::w:tblPrEx]'
    '//w:trPr/w:cantSplit[preceding-sibling::w:trHeight or preceding-sibling::w:tblHeader]'
    '//*[self::w:tblBorders or self::w:tcBorders]/w:bottom[following-sibling::w:top or following-sibling::w:left or preceding-sibling::w:right]'
  ) -join ' | '
  Assert-Layout ($null -eq $document.SelectSingleNode($outOfOrder, $ns)) 'Modified OOXML properties must follow schema order.'
  $title = Get-BodyParagraph 'Academic layout test'
  Assert-ParagraphLayout $title 'center' 'document title'
  Assert-Layout ($null -ne $title.SelectSingleNode('w:r/w:rPr/w:b', $ns)) 'The single H1 should be the bold document title.'
  $introduction = Get-BodyParagraph '1. Introduction'
  Assert-Layout ($null -ne $introduction.SelectSingleNode('w:pPr/w:pageBreakBefore', $ns)) 'The Introduction must start a new page.'
  Assert-Layout ((Count-PrecedingBlanks $introduction) -eq 0) 'There must be no blank paragraphs before the forced page break.'
  $methods = Get-BodyParagraph '2. Methods'
  Assert-ParagraphLayout $methods 'left' 'Methods'
  Assert-Layout ($null -ne $methods.SelectSingleNode('w:pPr/w:keepNext', $ns)) 'Headings must stay with the next paragraph.'
  Assert-Layout ($null -eq $methods.SelectSingleNode('w:pPr/w:pStyle | w:r/w:rPr/w:i', $ns)) 'Top-level section headings must use direct bold formatting.'
  $subsection = Get-BodyParagraph '2.1. Study Area'
  Assert-Layout ($null -ne $subsection.SelectSingleNode('w:r/w:rPr[w:b and w:i]', $ns)) 'Second-level sections must be bold italic.'
  Assert-Layout ((Count-PrecedingBlanks $subsection) -eq 1) 'A subsection needs one preceding blank paragraph.'
  foreach ($name in '2. Methods', 'Declarations', 'References') {
    Assert-Layout ((Count-PrecedingBlanks (Get-BodyParagraph $name)) -eq 3) "Expected three blank paragraphs before '$name'."
  }

  $captionsAndNotes = @(
    'Figure 1. Sample caption.'
    'a, Panel description.'
    'Note: Figure note.'
    'Table 1. Sample table.'
    'The values are estimated coefficients.'
    'Source: Sample data.'
    'Figure 2. Fixed-width image.'
    'Figure 3. Fixed-height image.'
    'Implicit caption for the tall image'
  )
  foreach ($name in $captionsAndNotes) {
    $paragraph = Get-BodyParagraph $name
    Assert-ParagraphLayout $paragraph 'left' $name
    Assert-NoPagination $paragraph
  }
  foreach ($name in $captionsAndNotes | Where-Object { $_ -ne 'Table 1. Sample table.' }) {
    Assert-Layout ((Count-PrecedingBlanks (Get-BodyParagraph $name)) -eq 0) "Unexpected blank within a caption or table group before '$name'."
  }
  foreach ($name in 'This paragraph introduces the manuscript.', 'Adding age group is the next comparison.', 'First item', 'Second item') {
    Assert-ParagraphLayout (Get-BodyParagraph $name) 'both' $name
  }
  Assert-Layout ((Count-PrecedingBlanks (Get-BodyParagraph 'Second item')) -eq 0) 'Consecutive list items must have no intervening blank.'
  $equation = $document.SelectSingleNode('/w:document/w:body/w:p[m:oMathPara]', $ns)
  Assert-Layout ($equation -and (Count-PrecedingBlanks $equation) -eq 1) 'An editable display equation must have one preceding blank.'
  foreach ($name in 'Author A. First reference.', 'Author B. Second reference.') {
    $reference = Get-BodyParagraph $name
    Assert-ParagraphLayout $reference 'both' $name
    Assert-Layout ($null -ne $reference.SelectSingleNode('w:pPr/w:ind[@w:left="720" and @w:hanging="720"]', $ns)) "Missing hanging indent for '$name'."
  }
  Assert-Layout ((Count-PrecedingBlanks (Get-BodyParagraph 'Author B. Second reference.')) -eq 0) 'Consecutive references must have no intervening blank.'

  $table = $document.SelectSingleNode('//w:tbl', $ns)
  Assert-Layout ($null -ne $table.SelectSingleNode('w:tblPr/w:jc[@w:val="left"]', $ns)) 'The table must be left aligned.'
  Assert-Layout ($null -ne $table.SelectSingleNode('w:tr[1]/w:trPr/w:tblHeader', $ns)) 'The first table row should repeat as a header.'
  Assert-Layout ($table.SelectNodes('w:tr[not(w:trPr/w:cantSplit)]', $ns).Count -eq 0) 'Every table row must stay intact.'
  Assert-ParagraphLayout ($table.SelectSingleNode('w:tr[2]/w:tc[1]/w:p', $ns)) 'left' 'default-aligned cell'
  $negative = $table.SelectSingleNode('w:tr[2]/w:tc[2]/w:p', $ns)
  Assert-ParagraphLayout $negative 'right' 'right-aligned cell'
  Assert-Layout ((Get-Text $negative) -ceq '−0.12') 'The numeric cell lost the Unicode minus sign.'
  Assert-Layout ($null -ne $table.SelectSingleNode('w:tblPr/w:tblBorders[w:top/@w:sz="12" and w:bottom/@w:sz="12" and w:insideH/@w:val="nil" and w:insideV/@w:val="nil"]', $ns)) 'The table exterior rules are incorrect.'
  Assert-Layout ($null -ne $table.SelectSingleNode('w:tr[1]/w:tc/w:tcPr/w:tcBorders/w:bottom[@w:val="single" and @w:sz="8"]', $ns)) 'The header needs an 8-unit bottom rule.'
  Assert-Layout ($null -ne $table.SelectSingleNode('w:tr[last()]/w:tc/w:tcPr/w:tcBorders/w:bottom[@w:val="single" and @w:sz="12"]', $ns)) 'The bottom row needs a 12-unit bottom rule.'

  $figures = $document.SelectNodes('/w:document/w:body/w:p[.//w:drawing and not(.//w:t)]', $ns)
  Assert-Layout ($figures.Count -eq 5) "Expected five standalone figures. Found $($figures.Count)."
  foreach ($figure in $figures) {
    Assert-ParagraphLayout $figure 'center' 'figure'
    Assert-NoPagination $figure
    Assert-Layout ($figure.SelectNodes('.//pic:spPr/a:ln | .//wp:effectExtent[@t!="0"]', $ns).Count -eq 0) 'Figure geometry includes an outline or top effect.'
  }
  $firstExtent = $figures[0].SelectSingleNode('.//wp:extent', $ns)
  Assert-Layout ($firstExtent.GetAttribute('cx') -eq '5943600' -and [Math]::Abs([long]$firstExtent.GetAttribute('cy') - 2971800) -le 1) 'The first figure must fill 6.5 in and retain its aspect ratio.'
  Assert-Layout ($null -ne $figures[0].SelectSingleNode('.//wp:docPr[@descr="Figure 1. Sample caption." and @title=""]', $ns)) 'The explicit caption must retain drawing alternative text.'
  Assert-Layout ($null -ne $figures[0].SelectSingleNode('.//pic:cNvPr[@descr="Figure 1. Sample caption."]', $ns)) 'The picture must retain alternative text.'
  Assert-Layout ($null -ne $figures[1].SelectSingleNode('.//wp:extent[@cx="1828800"]', $ns)) 'Explicit Markdown width was overridden.'
  Assert-Layout ($null -ne $figures[1].SelectSingleNode('.//wp:docPr[@title="Original tooltip"]', $ns)) 'The original image tooltip was lost.'
  Assert-Layout ($null -ne $figures[2].SelectSingleNode('.//wp:extent[@cy="914400"]', $ns)) 'Explicit HTML height was overridden.'
  Assert-Layout ($null -ne $figures[3].SelectSingleNode('.//wp:extent[@cy="8229600"]', $ns)) 'A tall figure must fit within the printable height.'
  Assert-Layout ([long]$figures[4].SelectSingleNode('.//wp:extent', $ns).GetAttribute('cx') -lt 5943600) 'The uncaptioned figure should retain its original width.'

  $first = $document.SelectSingleNode('/w:document/w:body/w:p[1]', $ns)
  Assert-Layout ($first -eq $title) 'Unexpected initial blank paragraph.'
  $blanks = $document.SelectNodes('/w:document/w:body/w:p[not(.//w:t or .//w:drawing or .//m:oMath or w:pPr/w:sectPr)]', $ns)
  Assert-Layout ($blanks.Count -gt 0) 'Expected plain blank paragraphs.'
  foreach ($blank in $blanks) {
    Assert-NoPagination $blank
    Assert-Layout ($null -ne $blank.SelectSingleNode('self::w:p[count(*)=1]/w:pPr[count(*)=2 and w:spacing[@w:before="0" and @w:after="0" and @w:line="360" and @w:lineRule="auto"] and w:rPr[w:sz/@w:val="24" and w:szCs/@w:val="24"]]', $ns)) 'A blank paragraph has extraneous content or formatting.'
  }
  $section = $document.SelectSingleNode('/w:document/w:body/w:sectPr', $ns)
  Assert-Layout ($null -ne $section.SelectSingleNode('w:pgSz[@w:w="12240" and @w:h="15840"]', $ns)) 'The page must be Letter size.'
  Assert-Layout ($null -ne $section.SelectSingleNode('w:pgMar[@w:top="1440" and @w:right="1440" and @w:bottom="1440" and @w:left="1440"]', $ns)) 'The margins must be one inch.'
  Assert-Layout ($null -ne $section.SelectSingleNode('w:docGrid[@w:linePitch="360"]', $ns)) 'The document grid must retain a 360-twip line pitch.'

  $settings = Read-WordPart $output 'settings'
  $settingsNs = New-WordNamespaces $settings
  Assert-Layout ($null -ne $settings.SelectSingleNode('//w:compatSetting[@w:name="compatibilityMode" and @w:val="15"]', $settingsNs)) 'Word compatibility mode must be 15.'

  $supplementSource = Join-Path $tmp 'supplement.md'
  $supplementOutput = Join-Path $tmp 'supplement.docx'
  @'
---
title: YAML supplement title
---

# S1. First analysis

First analysis text.

# S2. Second analysis

## Subsection

### Deep heading

Second analysis text.

# Appendix

## Appendix A

### Further details

Appendix prose.
'@ | Set-Content -LiteralPath $supplementSource -Encoding UTF8

  Render-Manuscript $supplementSource $supplementOutput
  $document = Read-WordPart $supplementOutput 'document'
  $ns = New-WordNamespaces $document
  Assert-ParagraphLayout (Get-BodyParagraph 'YAML supplement title') 'center' 'YAML title'
  Assert-ParagraphLayout (Get-BodyParagraph 'S1. First analysis') 'left' 'supplement section'
  Assert-Layout ((Count-PrecedingBlanks (Get-BodyParagraph 'S2. Second analysis')) -eq 3) 'A major supplement section needs three preceding blank paragraphs.'
  $deep = Get-BodyParagraph '2.1.1. Deep heading'
  Assert-Layout ($null -ne $deep.SelectSingleNode('w:r/w:rPr[w:i and not(w:b)]', $ns)) 'Deep headings must be italic.'
  [void](Get-BodyParagraph 'Appendix A')
  [void](Get-BodyParagraph 'Further details')

  $legacyOutput = Join-Path $tmp 'thesis.docx'
  Render-Manuscript $source $legacyOutput (Join-Path $skillRoot 'assets\legacy_thesis_reference.docx')
  $document = Read-WordPart $legacyOutput 'document'
  $ns = New-WordNamespaces $document
  Assert-Layout ($null -ne (Get-BodyParagraph 'Academic layout test').SelectSingleNode('w:pPr/w:pStyle', $ns)) 'Legacy exports must preserve Word Heading styles.'
  Assert-Layout ($null -ne $document.SelectSingleNode('//w:tbl/w:tblPr/w:tblBorders/w:top[@w:sz="12"]', $ns)) 'Legacy exports must retain three-line borders.'
  $settings = Read-WordPart $legacyOutput 'settings'
  $settingsNs = New-WordNamespaces $settings
  Assert-Layout ($null -ne $settings.SelectSingleNode('//w:compatSetting[@w:name="compatibilityMode" and @w:val="15"]', $settingsNs)) 'Legacy exports must use Word compatibility mode 15.'

  Write-Output 'PASS: minimal academic Word layout verified.'
} finally {
  if ((Split-Path -Parent ([IO.Path]::GetFullPath($tmp))) -eq $tempRoot.TrimEnd('\', '/') -and
      (Test-Path -LiteralPath $tmp)) {
    Remove-Item -LiteralPath $tmp -Recurse -Force
  }
}
