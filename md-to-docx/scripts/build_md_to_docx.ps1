param(
  [string]$WorkspaceRoot,
  [string]$SourcePath,
  [string]$OutputPath,
  [string]$ReferenceDocPath,
  [string]$BibliographyPath,
  [string]$LuaFilterPath
)

$ErrorActionPreference = 'Stop'

$skillRoot = Split-Path $PSScriptRoot -Parent
$bundledReference = Join-Path $skillRoot 'assets\default_reference.docx'
$bundledFilter = Join-Path $skillRoot 'assets\docx_blank_lines.lua'
$wNs = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
$referencesHeading = '^(References|Bibliography|参考文献)$'
$stopNumberingHeadings = '^(References|Bibliography|Supplementary Materials?|Appendix|Appendices|参考文献|补充材料|附录)$'
$unnumberedHeadings = '^(Abstract|Highlights|Keywords|Declarations|Acknowledgments|Acknowledgements|Author Contributions|Funding|Data Availability|Code Availability|Competing Interests|Conflicts? of Interest|Ethics Statement|References|Bibliography|Supplementary Materials?|Appendix|Appendices|摘要|关键词|致谢|声明|参考文献|补充材料|附录)$'
$majorUnnumberedHeadings = '^(Declarations|Acknowledgments|Acknowledgements|References|Bibliography|Supplementary Materials?|声明|致谢|参考文献|补充材料)$'
$tableTitlePattern = '^\s*(?:(?:Table|Supplementary\s+Table|Appendix\s+Table)\s+[A-Za-z0-9]+(?:[.-][A-Za-z0-9]+)*[.:]\s|表\s*[A-Za-z0-9]+)'
$figureCaptionPattern = '^\s*(?:(?:Figure|Fig\.|Supplementary\s+Figure|Appendix\s+Figure)\s+[A-Za-z0-9]+(?:[.-][A-Za-z0-9]+)*[.:]\s|图\s*[A-Za-z0-9]+)'
$tableNotePattern = '^(?:Note|Notes|Source|Sources|Abbreviations)\s*[:.]'
$figureNotePattern = '^(?:Note|Notes|Source|Sources|Abbreviations|Map\s+data\s+are\s+from|Open\s+squares|Filled\s+circles|Error\s+bars|Shaded\s+(?:areas|bands)|Dashed\s+lines|Solid\s+lines)\b'

function Resolve-WorkspaceRoot {
  param([string]$StartPath)

  $current = Resolve-Path $StartPath
  while ($true) {
    if (Test-Path (Join-Path $current '.codex\project.yaml')) {
      return $current
    }
    $parent = Split-Path $current -Parent
    if (-not $parent -or $parent -eq $current) {
      return $null
    }
    $current = $parent
  }
}

function Get-YamlValue {
  param(
    [string]$YamlPath,
    [string]$Key
  )

  if (-not (Test-Path -LiteralPath $YamlPath)) {
    return $null
  }

  $pattern = '^\s*' + [regex]::Escape($Key) + ':\s*(.+?)\s*$'
  foreach ($line in Get-Content -LiteralPath $YamlPath) {
    if ($line -match $pattern) {
      $raw = $matches[1].Trim()
      if ($raw -match '^(#.*)?$') { return $null }
      $hashPos = $raw.IndexOf('#')
      if ($hashPos -ge 0) {
        $raw = $raw.Substring(0, $hashPos).Trim()
      }
      if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
      if ($raw -eq 'null' -or $raw -eq '~') { return $null }
      if (($raw.StartsWith('"') -and $raw.EndsWith('"')) -or ($raw.StartsWith("'") -and $raw.EndsWith("'"))) {
        $raw = $raw.Substring(1, $raw.Length - 2)
      }
      return $raw
    }
  }
  return $null
}

function Convert-MdImagePath {
  param(
    [string]$Candidate,
    [string]$WorkspaceRoot,
    [string]$SourceDir
  )

  $path = $Candidate.Trim() -replace '\\', '/'
  if ($path.StartsWith('./')) {
    $path = $path.Substring(2)
  }
  if ([System.IO.Path]::IsPathRooted($path)) {
    return $path
  }
  $fromSourceDir = Join-Path $SourceDir ($path -replace '/', '\')
  if (Test-Path -LiteralPath $fromSourceDir) {
    return $fromSourceDir
  }
  $fromRoot = Join-Path $WorkspaceRoot ($path -replace '/', '\')
  if (Test-Path -LiteralPath $fromRoot) {
    return $fromRoot
  }
  return $null
}

function Convert-EmfWmfToPng {
  param(
    [string]$InputPath
  )
  Add-Type -AssemblyName System.Drawing
  $pngPath = [System.IO.Path]::ChangeExtension($InputPath, '.png')
  $img = [System.Drawing.Image]::FromFile($InputPath)
  try {
    $img.Save($pngPath, [System.Drawing.Imaging.ImageFormat]::Png)
  } finally {
    $img.Dispose()
  }
  return $pngPath
}

function Normalize-TeXExpression {
  param([string]$Expression)

  return ($Expression -replace '\^\{\}', '' -replace '_\{\}', '')
}

function Normalize-PandocMath {
  param(
    [string]$Content,
    $Warnings,
    $Fixes
  )

  $fencedMathPattern = '(?ms)^[ \t]*```[ \t]*math[ \t]*\r?\n(?<expr>.*?)(?:\r?\n)[ \t]*```[ \t]*$'
  $Content = [regex]::Replace(
    $Content,
    $fencedMathPattern,
    [System.Text.RegularExpressions.MatchEvaluator]{
      param($match)
      $expression = Normalize-TeXExpression -Expression $match.Groups['expr'].Value.Trim()
      $Fixes.Add('Converted a fenced ``` math block to Pandoc display math.')
      return '$$' + [Environment]::NewLine + $expression + [Environment]::NewLine + '$$'
    }
  )

  $inlineCodeMathPattern = '\$`(?<expr>[^`\r\n]+)`\$'
  $Content = [regex]::Replace(
    $Content,
    $inlineCodeMathPattern,
    [System.Text.RegularExpressions.MatchEvaluator]{
      param($match)
      $expression = Normalize-TeXExpression -Expression $match.Groups['expr'].Value
      $Fixes.Add('Removed code backticks from an inline TeX expression.')
      return '$' + $expression + '$'
    }
  )

  if ($Content -match '(?m)^[ \t]*```[ \t]*math[ \t]*$') {
    $Warnings.Add('Unconverted fenced math remains. Use $$...$$ for Word equations.')
  }
  if ($Content -match '\$`|`\$') {
    $Warnings.Add('Malformed inline math remains. Do not place code backticks inside $...$.')
  }

  return $Content
}

function Get-HtmlImageAttribute {
  param([string]$Tag, [string]$Name)

  $pattern = '\s' + [regex]::Escape($Name) + '\s*=\s*(?:"([^"]*)"|''([^'']*)''|([^\s>]+))'
  $attribute = [regex]::Match($Tag, $pattern, 'IgnoreCase')
  if ($attribute.Success) {
    return [System.Net.WebUtility]::HtmlDecode($attribute.Groups[1].Value + $attribute.Groups[2].Value + $attribute.Groups[3].Value)
  }
  return ''
}

function Prepare-MarkdownForPandoc {
  param(
    [string]$SourcePath,
    [string]$WorkspaceRoot,
    [string]$TempDir
  )

  $sourceDir = [System.IO.Path]::GetDirectoryName($SourcePath)
  $raw = Get-Content -LiteralPath $SourcePath -Raw -Encoding UTF8
  $warnings = New-Object System.Collections.Generic.List[string]
  $fixes = New-Object System.Collections.Generic.List[string]
  $images = New-Object 'System.Collections.Generic.List[object]'
  $imageMarker = 'md-to-docx-' + [guid]::NewGuid().ToString('N') + '-'
  $content = Normalize-PandocMath -Content $raw -Warnings $warnings -Fixes $fixes

  if ($content -match '(?is)<table\b') {
    $warnings.Add('Detected HTML <table> blocks. Prefer Pandoc Markdown tables for stable Word output.')
  }
  if ($content -match '(?is)<(td|th)[^>]*(rowspan|colspan)\s*=') {
    $warnings.Add('Detected rowspan/colspan in HTML tables. This is a common source of Word table layout issues.')
  }

  # Match code before images so image syntax used as an example stays intact.
  $code = '(?ms:^[ ]{0,3}(?<fence>\x60{3,}|~{3,})[^\r\n]*\r?\n.*?^[ ]{0,3}\k<fence>[\t ]*(?:\r?\n|\z))|(?<ticks>\x60+)[^\r\n]*?\k<ticks>'
  $htmlImage = '(?<html>(?i:<img\b)(?:"[^"]*"|''[^'']*''|[^''">])*>)'
  $mdImage = '(?<markdown>(?<!\\)!\[(?<alt>(?:\\.|[^\\\]\r\n])*)\]\((?<path><[^>\r\n]+>|(?:[^()\s]|\([^()\s]*\))+)(?:[ \t]+(?<quote>["''])(?<title>[^\r\n]*?)\k<quote>)?\)(?<attrs>\{[^}\r\n]+\})?)'
  $content = [regex]::Replace($content, "$code|$htmlImage|$mdImage", [System.Text.RegularExpressions.MatchEvaluator]{
    param($image)
    if (!$image.Groups['html'].Success -and !$image.Groups['markdown'].Success) { return $image.Value }

    $alt = $image.Groups['alt'].Value
    $candidate = $image.Groups['path'].Value
    $attrs = $image.Groups['attrs'].Value
    $title = $image.Groups['title'].Value
    $isHtml = $image.Groups['html'].Success
    if ($isHtml) {
      $candidate = Get-HtmlImageAttribute $image.Value 'src'
      if ([string]::IsNullOrWhiteSpace($candidate)) { return $image.Value }
      $alt = (Get-HtmlImageAttribute $image.Value 'alt') -replace '([\\\[\]])', '\$1'
      $title = (Get-HtmlImageAttribute $image.Value 'title') -replace '"', '\"'
      $css = Get-HtmlImageAttribute $image.Value 'style'
      $dimensions = foreach ($axis in 'width', 'height') {
        $cssDimension = [regex]::Match($css, "(?i)(?:^|;)\s*$axis\s*:\s*([0-9.]+(?:in|cm|mm|px|pt|pc|%))\s*(?:;|$)")
        $dimension = if ($cssDimension.Success) { $cssDimension.Groups[1].Value } else { Get-HtmlImageAttribute $image.Value $axis }
        if ($dimension -match '^[0-9.]+(?:in|cm|mm|px|pt|pc|%)?$') { "$axis=$dimension" }
      }
      if ($dimensions) { $attrs = '{' + ($dimensions -join ' ') + '}' }
    }

    $candidate = $candidate.Trim('<', '>')
    $resolved = $null
    if ($candidate -notmatch '^(?:[a-z][a-z0-9+.-]+:|//)') {
      $resolved = Convert-MdImagePath -Candidate $candidate -WorkspaceRoot $WorkspaceRoot -SourceDir $sourceDir
      if (!$resolved -or !(Test-Path -LiteralPath $resolved -PathType Leaf)) {
        $warnings.Add("Image path not found: '$candidate'")
        $resolved = $null
      }
    }
    if ($resolved -and ($resolved -match '\.(emf|wmf)$')) {
      try {
        $resolved = Convert-EmfWmfToPng -InputPath $resolved
        $fixes.Add("Converted vector image '$candidate' to PNG for Pandoc compatibility.")
      } catch {
        $warnings.Add("Failed to convert '$candidate' to PNG: $($_.Exception.Message)")
      }
    }
    $imagePath = if ($resolved) { $resolved -replace '\\', '/' } else { $candidate -replace '\\', '/' }

    $savedAlt = ''
    if (![string]::IsNullOrWhiteSpace($alt)) {
      $before = $content.Substring(0, $image.Index)
      $after = $content.Substring($image.Index + $image.Length)
      if ($before -match '(?:\A|\r?\n[ \t]*\r?\n)[ \t]*\z' -and
          $after -match '^[ \t]*\r?\n(?:[ \t]*\r?\n)+[ \t]*\*{0,2}(?:Figure|Fig\.|Supplementary\s+Figure|Appendix\s+Figure|图)\s*[A-Za-z0-9]+') {
        $savedAlt = [regex]::Replace($alt, '\\([\p{P}\p{S}])', '$1')
        $alt = ''
      }
    }

    # A temporary title token ties each drawing to its source even when Pandoc skips or moves an image.
    $hasExplicitSize = $attrs -match '(?:\{|[ \t])(?:width|height)\s*='
    $token = $imageMarker + $images.Count
    $images.Add(@{ ExplicitSize = $hasExplicitSize; Alt = $savedAlt; Path = $imagePath })
    $quote = $image.Groups['quote'].Value
    if (!$quote) { $quote = '"' }
    return "![$alt](<$imagePath> $quote$title$token$quote)$attrs"
  })

  $pandocPath = $SourcePath
  if ($content -cne $raw) {
    $pandocPath = Join-Path $TempDir 'prepared.md'
    Set-Content -LiteralPath $pandocPath -Value $content -Encoding UTF8
  }
  return @{
    Path = $pandocPath
    Warnings = $warnings
    Fixes = $fixes
    Images = $images
    ImageMarker = $imageMarker
  }
}

function Resolve-ProjectPath {
  param(
    [string]$Root,
    [string]$RelativePath
  )

  if ([string]::IsNullOrWhiteSpace($RelativePath)) {
    return $null
  }
  if ([System.IO.Path]::IsPathRooted($RelativePath)) {
    return $RelativePath
  }
  return (Join-Path $Root $RelativePath)
}

function Ensure-WmlChild {
  param($Parent, [string]$Name, [switch]$First)

  $child = $Parent.SelectSingleNode("w:$Name", $nsm)
  if (!$child) {
    $child = $Parent.OwnerDocument.CreateElement('w', $Name, $wNs)
    if ($First) { [void]$Parent.PrependChild($child) } else { [void]$Parent.AppendChild($child) }
  }
  return $child
}

function Set-WmlProperty {
  param($Parent, [string]$Name, [hashtable]$Attributes = @{})

  $child = Ensure-WmlChild $Parent $Name
  foreach ($key in $Attributes.Keys) {
    [void]$child.SetAttribute($key, $wNs, $Attributes[$key])
  }
  return $child
}

function Remove-WmlChildren {
  param($Parent, [string]$XPath)

  foreach ($node in $Parent.SelectNodes($XPath, $nsm)) {
    [void]$Parent.RemoveChild($node)
  }
}

function Set-WmlToggle {
  param($Parent, [string]$Name, [bool]$Enabled)

  if ($Enabled) {
    (Ensure-WmlChild $Parent $Name).RemoveAttribute('val', $wNs)
  } else {
    Remove-WmlChildren $Parent "w:$Name"
  }
}

function Set-Border {
  param($Borders, [string]$Name, [string]$Value, [string]$Size)

  $border = Set-WmlProperty $Borders $Name @{ val = $Value }
  if ($Value -eq 'single') {
    [void]$border.SetAttribute('sz', $wNs, $Size)
    [void]$border.SetAttribute('space', $wNs, '0')
    [void]$border.SetAttribute('color', $wNs, '000000')
  } else {
    foreach ($name in 'sz', 'space', 'color') { $border.RemoveAttribute($name, $wNs) }
  }
}

function Set-MinimalRunSize {
  param($Properties)

  [void](Set-WmlProperty $Properties 'sz' @{ val = '24' })
  [void](Set-WmlProperty $Properties 'szCs' @{ val = '24' })
}

function Set-MinimalParagraph {
  param($Paragraph, [string]$Alignment, [switch]$KeepAlignment)

  $properties = Ensure-WmlChild $Paragraph 'pPr' -First
  Remove-WmlChildren $properties 'w:keepNext | w:keepLines | w:pageBreakBefore | w:outlineLvl | w:suppressLineNumbers'
  $spacing = Set-WmlProperty $properties 'spacing' @{ before = '0'; after = '0'; line = '360'; lineRule = 'auto' }
  foreach ($name in 'beforeLines', 'afterLines', 'beforeAutospacing', 'afterAutospacing') {
    $spacing.RemoveAttribute($name, $wNs)
  }
  if ($Alignment -and (!$KeepAlignment -or !$properties.SelectSingleNode('w:jc', $nsm))) {
    [void](Set-WmlProperty $properties 'jc' @{ val = $Alignment })
  }
  Set-MinimalRunSize (Ensure-WmlChild $properties 'rPr')
  foreach ($run in $Paragraph.SelectNodes('.//w:r', $nsm)) {
    $runProperties = Ensure-WmlChild $run 'rPr' -First
    $fonts = Set-WmlProperty $runProperties 'rFonts' @{ ascii = 'Times New Roman'; hAnsi = 'Times New Roman'; cs = 'Times New Roman' }
    foreach ($name in 'asciiTheme', 'hAnsiTheme', 'cstheme') { $fonts.RemoveAttribute($name, $wNs) }
    Set-MinimalRunSize $runProperties
  }
  return $properties
}

function Get-ParagraphText {
  param($Paragraph)

  return (-join ($Paragraph.SelectNodes('.//w:t', $nsm) | ForEach-Object InnerText)).Trim()
}

function Convert-HeadingsToMinimalBody {
  param($Doc)

  $headings = @(
    foreach ($p in $Doc.SelectNodes('//w:p[w:pPr/w:pStyle]', $nsm)) {
      $style = $p.SelectSingleNode('w:pPr/w:pStyle', $nsm).GetAttribute('val', $wNs)
      if ($style -eq 'Title') {
        @{ Node = $p; Level = 0; Text = (Get-ParagraphText $p) }
      } elseif ($style -match '^(?:Heading)?([1-9])$') {
        @{ Node = $p; Level = [int]$Matches[1]; Text = (Get-ParagraphText $p) }
      }
    }
  )

  $baseSectionLevel = 1
  if ($headings.Count -gt 0 -and $headings[0].Level -eq 1 -and
      @($headings | Where-Object { $_.Level -le 1 }).Count -eq 1) {
    $headings[0].Level = 0
    $baseSectionLevel = 2
  }

  $numbering = $true
  $sawAbstract = $false
  $counters = [int[]]::new(9)
  $layout = @{}
  foreach ($heading in $headings) {
    $p = $heading.Node
    $text = $heading.Text
    $isTitle = $heading.Level -eq 0
    $level = [Math]::Max(1, $heading.Level - $baseSectionLevel + 1)
    $unnumbered = $text -match $unnumberedHeadings
    $introduction = $text -match '^(?:1\.\s+)?Introduction$'
    $major = !$isTitle -and ($text -match $majorUnnumberedHeadings)
    $pageBreak = !$isTitle -and $introduction -and $sawAbstract

    if (!$isTitle) {
      if ($text -match '^(Abstract|摘要)$') { $sawAbstract = $true }
      if ($text -match $stopNumberingHeadings) { $numbering = $false }
    }

    if (!$isTitle -and !$unnumbered) {
      if ($text -match '^((?:S|A)?\d+(?:\.\d+)*\.?|Appendix\s+[A-Z0-9]+|Section\s+S?\d+)\s+') {
        if ($numbering -and $Matches[1] -match '^[SA]?(\d+(?:\.\d+)*)\.?$') {
          $components = $Matches[1] -split '\.'
          [Array]::Clear($counters, 0, $counters.Length)
          for ($i = 0; $i -lt [Math]::Min($components.Count, $counters.Length); $i++) {
            $value = 0
            if ([int]::TryParse($components[$i], [ref]$value)) { $counters[$i] = $value }
          }
        }
      } elseif ($numbering) {
        $counters[$level - 1] += 1
        [Array]::Clear($counters, $level, $counters.Length - $level)
        $prefix = (($counters[0..($level - 1)] | Where-Object { $_ -gt 0 }) -join '.') + '. '
        $firstText = $p.SelectSingleNode('.//w:t', $nsm)
        if ($firstText) {
          $firstText.InnerText = $prefix + $firstText.InnerText
          $text = $prefix + $text
        }
      }
      $major = $level -eq 1 -and $text -match '^S?(?:[2-9]|[1-9]\d+)\.\s+'
    }

    $alignment = if ($isTitle) { 'center' } else { 'left' }
    $properties = Set-MinimalParagraph $p $alignment
    Remove-WmlChildren $properties 'w:pStyle | w:numPr'
    Set-WmlToggle $properties 'keepNext' (!$isTitle)
    Set-WmlToggle $properties 'pageBreakBefore' $pageBreak
    $bold = $isTitle -or $unnumbered -or $level -le 2
    $italic = !$isTitle -and !$unnumbered -and $level -ge 2
    foreach ($run in $p.SelectNodes('.//w:r/w:rPr', $nsm)) {
      foreach ($name in 'b', 'bCs') { Set-WmlToggle $run $name $bold }
      foreach ($name in 'i', 'iCs') { Set-WmlToggle $run $name $italic }
    }

    $layout[$p] = @{
      Kind = $(if ($isTitle) { 'title' } else { 'heading' })
      Major = $major
      PageBreak = $pageBreak
    }
  }
  return $layout
}

function Restore-ImageMetadata {
  param($Doc, $Prepared)

  $explicitDrawings = @{}
  $pattern = [regex]::Escape($Prepared.ImageMarker) + '(\d+)$'
  foreach ($drawing in $Doc.SelectNodes('//w:drawing', $nsm)) {
    $docPr = $drawing.SelectSingleNode('.//wp:docPr', $nsm)
    if (!$docPr -or $docPr.GetAttribute('title') -notmatch $pattern) { continue }

    $image = $Prepared.Images[[int]$Matches[1]]
    $title = $docPr.GetAttribute('title') -replace $pattern, ''
    [void]$docPr.SetAttribute('title', $title)
    if ($image.ExplicitSize) { $explicitDrawings[$drawing] = $true }
    if (!$image.Alt) { continue }

    if ([string]::IsNullOrWhiteSpace($docPr.GetAttribute('descr'))) {
      [void]$docPr.SetAttribute('descr', $image.Alt)
    }
    foreach ($picture in $drawing.SelectNodes('.//pic:cNvPr', $nsm)) {
      $description = $picture.GetAttribute('descr')
      if ([string]::IsNullOrWhiteSpace($description) -or $description -ceq $image.Path) {
        [void]$picture.SetAttribute('descr', $image.Alt)
      }
    }
  }
  return $explicitDrawings
}

function Set-MinimalFigure {
  param($Paragraph, [bool]$Captioned, $ExplicitDrawings)

  [void](Set-MinimalParagraph $Paragraph 'center')
  foreach ($outline in $Paragraph.SelectNodes('.//pic:pic/pic:spPr/a:ln', $nsm)) {
    [void]$outline.ParentNode.RemoveChild($outline)
  }
  foreach ($effect in $Paragraph.SelectNodes('.//wp:effectExtent', $nsm)) {
    [void]$effect.SetAttribute('t', '0')
  }
  if (!$Captioned) { return }

  $section = $Paragraph.SelectSingleNode('following::w:sectPr[w:pgSz and w:pgMar][1]', $nsm)
  if (!$section) { return }
  $page = $section.SelectSingleNode('w:pgSz', $nsm)
  $margins = $section.SelectSingleNode('w:pgMar', $nsm)
  $width = ([long]$page.GetAttribute('w', $wNs) - [long]$margins.GetAttribute('left', $wNs) - [long]$margins.GetAttribute('right', $wNs)) * 635
  $height = ([long]$page.GetAttribute('h', $wNs) - [long]$margins.GetAttribute('top', $wNs) - [long]$margins.GetAttribute('bottom', $wNs)) * 635
  if ($width -le 0 -or $height -le 0) { return }

  foreach ($drawing in $Paragraph.SelectNodes('.//w:drawing', $nsm)) {
    if ($ExplicitDrawings.ContainsKey($drawing)) { continue }
    $extent = $drawing.SelectSingleNode('.//wp:extent', $nsm)
    if (!$extent) { continue }
    $cx = [long]$extent.GetAttribute('cx')
    $cy = [long]$extent.GetAttribute('cy')
    if ($cx -le 0 -or $cy -le 0) { continue }

    $scale = [Math]::Min($width / $cx, $height / $cy)
    $scaledX = [Math]::Max(1, [long][Math]::Round($cx * $scale))
    $scaledY = [Math]::Max(1, [long][Math]::Round($cy * $scale))
    foreach ($size in @($extent) + @($drawing.SelectNodes('.//pic:pic/pic:spPr/a:xfrm/a:ext', $nsm))) {
      [void]$size.SetAttribute('cx', [string]$scaledX)
      [void]$size.SetAttribute('cy', [string]$scaledY)
    }
  }
}

function Set-AcademicTable {
  param($Table, [bool]$MinimalLayout)

  $properties = Ensure-WmlChild $Table 'tblPr' -First
  $borders = Ensure-WmlChild $properties 'tblBorders'
  if ($MinimalLayout) { [void](Set-WmlProperty $properties 'jc' @{ val = 'left' }) }
  Remove-WmlChildren $borders 'w:start | w:end'
  Set-Border $borders 'top' 'single' '12'
  Set-Border $borders 'bottom' 'single' '12'
  foreach ($name in 'left', 'right', 'insideH', 'insideV') { Set-Border $borders $name 'nil' }

  $rows = $Table.SelectNodes('w:tr', $nsm)
  for ($i = 0; $i -lt $rows.Count; $i++) {
    $row = $rows[$i]
    if ($MinimalLayout) {
      $rowProperties = $row.SelectSingleNode('w:trPr', $nsm)
      if (!$rowProperties) {
        $rowProperties = $row.OwnerDocument.CreateElement('w', 'trPr', $wNs)
        [void]$row.InsertAfter($rowProperties, $row.SelectSingleNode('w:tblPrEx', $nsm))
      }
      Set-WmlToggle $rowProperties 'cantSplit' $true
      if ($i -eq 0) { Set-WmlToggle $rowProperties 'tblHeader' $true }
    }
    foreach ($cell in $row.SelectNodes('w:tc', $nsm)) {
      $cellProperties = Ensure-WmlChild $cell 'tcPr' -First
      $cellBorders = Ensure-WmlChild $cellProperties 'tcBorders'
      Remove-WmlChildren $cellBorders 'w:start | w:end'
      foreach ($name in 'top', 'left', 'bottom', 'right', 'insideH', 'insideV', 'tl2br', 'tr2bl') {
        if ($name -in 'tl2br', 'tr2bl' -and !$cellBorders.SelectSingleNode("w:$name", $nsm)) { continue }
        Set-Border $cellBorders $name 'nil'
      }
      if ($i -eq 0) {
        Set-Border $cellBorders 'top' 'single' '12'
        Set-Border $cellBorders 'bottom' 'single' '8'
      }
      if ($i -eq $rows.Count - 1) { Set-Border $cellBorders 'bottom' 'single' '12' }
    }
  }
}

function Set-MinimalBodyLayout {
  param($Doc, $Headings, $ExplicitDrawings)

  $body = $Doc.SelectSingleNode('/w:document/w:body', $nsm)
  $blocks = New-Object 'System.Collections.Generic.List[object]'
  $inReferences = $false
  $previousKind = ''
  foreach ($node in @($body.SelectNodes('w:p | w:tbl', $nsm))) {
    $style = $node.SelectSingleNode('w:pPr/w:pStyle/@w:val', $nsm).Value
    $text = Get-ParagraphText $node
    if ($node.LocalName -eq 'tbl') {
      $kind = 'table'
    } elseif ($Headings.ContainsKey($node)) {
      $kind = $Headings[$node].Kind
      $inReferences = $text -match $referencesHeading
    } elseif ($node.SelectSingleNode('w:pPr/w:sectPr', $nsm)) {
      $kind = 'section_break'
    } elseif (!$text -and $node.SelectSingleNode('.//w:drawing', $nsm)) {
      $kind = 'figure'
    } elseif ($node.SelectSingleNode('m:oMathPara', $nsm)) {
      $kind = 'equation'
    } elseif ($node.SelectSingleNode('w:pPr/w:numPr', $nsm)) {
      $kind = 'list'
    } elseif ($style -eq 'TableCaption' -or $text -match $tableTitlePattern) {
      $kind = 'table_title'
    } elseif ($style -in 'ImageCaption', 'Caption' -or $text -match $figureCaptionPattern) {
      $kind = 'figure_caption'
    } elseif (!$text) {
      # Preserve meaningful markup such as bookmarks, explicit breaks, and fields.
      if ($node.SelectSingleNode('w:bookmarkStart | w:bookmarkEnd | .//w:r/*[not(self::w:rPr or self::w:t)] | .//m:oMath | .//w:fldSimple', $nsm)) {
        $kind = 'other'
      } else {
        [void]$body.RemoveChild($node)
        continue
      }
    } elseif ($node.SelectSingleNode('.//w:drawing', $nsm)) {
      $kind = 'prose'
    } elseif ($previousKind -eq 'table' -or ($previousKind -eq 'table_note' -and $text -match $tableNotePattern)) {
      $kind = 'table_note'
    } elseif ($previousKind -in 'figure_caption', 'figure_note' -and
      ($text -match $figureNotePattern -or (Test-BoldPanelLabel $node))) {
      $kind = 'figure_note'
    } elseif ($inReferences -or $style -eq 'Bibliography') {
      $kind = 'reference'
    } else {
      $kind = 'prose'
    }
    $blocks.Add(@{ Node = $node; Kind = $kind; Style = $style })
    $previousKind = $kind
  }

  $previousKind = ''
  $blankXml = '<w:p xmlns:w="' + $wNs + '"><w:pPr><w:spacing w:before="0" w:after="0" w:line="360" w:lineRule="auto"/><w:rPr><w:sz w:val="24"/><w:szCs w:val="24"/></w:rPr></w:pPr></w:p>'
  $fragment = $Doc.CreateDocumentFragment()
  $fragment.InnerXml = $blankXml
  $blank = $fragment.FirstChild

  for ($i = 0; $i -lt $blocks.Count; $i++) {
    $node = $blocks[$i].Node
    $kind = $blocks[$i].Kind
    $heading = $Headings[$node]
    $nextKind = if ($i + 1 -lt $blocks.Count) { $blocks[$i + 1].Kind }
    switch ($kind) {
      'figure' {
        Set-MinimalFigure $node ($nextKind -eq 'figure_caption' -or $blocks[$i].Style -eq 'CaptionedFigure') $ExplicitDrawings
      }
      { $_ -in 'figure_caption', 'figure_note', 'table_title', 'table_note' } {
        [void](Set-MinimalParagraph $node 'left')
      }
      'reference' {
        $properties = Set-MinimalParagraph $node 'both'
        $indent = Set-WmlProperty $properties 'ind' @{ left = '720'; hanging = '720' }
        foreach ($name in 'start', 'startChars', 'leftChars', 'hangingChars', 'firstLine', 'firstLineChars') {
          $indent.RemoveAttribute($name, $wNs)
        }
      }
      { $_ -in 'prose', 'list' } { [void](Set-MinimalParagraph $node 'both') }
      'equation' { [void](Set-MinimalParagraph $node) }
    }

    $sameGroup = switch ($kind) {
      'figure_caption' { $previousKind -eq 'figure' }
      'figure_note' { $previousKind -in 'figure_caption', 'figure_note' }
      'table' { $previousKind -eq 'table_title' }
      'table_note' { $previousKind -in 'table', 'table_note' }
      { $_ -in 'list', 'reference' } { $previousKind -eq $kind }
    }
    if ($previousKind -and !$sameGroup -and !$heading.PageBreak -and
        $kind -ne 'section_break' -and $previousKind -ne 'section_break') {
      $count = if ($heading.Major -and $previousKind -ne 'title') { 3 } else { 1 }
      for ($n = 0; $n -lt $count; $n++) {
        [void]$body.InsertBefore($blank.CloneNode($true), $node)
      }
    }
    $previousKind = $kind
  }
}

function Test-BoldPanelLabel {
  param($Paragraph)

  foreach ($run in $Paragraph.SelectNodes('.//w:r', $nsm)) {
    $text = Get-ParagraphText $run
    if (!$text) { continue }
    $bold = $run.SelectSingleNode('w:rPr/w:b', $nsm)
    return $bold -and $bold.GetAttribute('val', $wNs) -notin '0', 'false', 'off' -and $text -match '^\(?[A-Za-z]\)?[,.:]?$'
  }
  return $false
}

function Set-OoxmlPropertyOrder {
  param($Doc)

  # ECMA-376 Transitional property order. Keep extension children in their existing slots.
  $sequences = @{
    pPr = 'pStyle keepNext keepLines pageBreakBefore framePr widowControl numPr suppressLineNumbers pBdr shd tabs suppressAutoHyphens kinsoku wordWrap overflowPunct topLinePunct autoSpaceDE autoSpaceDN bidi adjustRightInd snapToGrid spacing ind contextualSpacing mirrorIndents suppressOverlap jc textDirection textAlignment textboxTightWrap outlineLvl divId cnfStyle rPr sectPr pPrChange'
    rPr = 'ins del moveFrom moveTo rStyle rFonts b bCs i iCs caps smallCaps strike dstrike outline shadow emboss imprint noProof snapToGrid vanish webHidden color spacing w kern position sz szCs highlight u effect bdr shd fitText vertAlign rtl cs em lang eastAsianLayout specVanish oMath rPrChange'
    tblPr = 'tblStyle tblpPr tblOverlap bidiVisual tblStyleRowBandSize tblStyleColBandSize tblW jc tblCellSpacing tblInd tblBorders shd tblLayout tblCellMar tblLook tblCaption tblDescription tblPrChange'
    trPr = 'cnfStyle divId gridBefore gridAfter wBefore wAfter cantSplit trHeight tblHeader tblCellSpacing jc hidden ins del trPrChange'
    tblBorders = 'top start left bottom end right insideH insideV'
    tcBorders = 'top start left bottom end right insideH insideV tl2br tr2bl'
    tcPr = 'cnfStyle tcW gridSpan hMerge vMerge tcBorders shd noWrap tcMar textDirection tcFitText vAlign hideMark cellIns cellDel cellMerge tcPrChange'
  }
  foreach ($name in $sequences.Keys) {
    $ranks = @{}
    $i = 0
    foreach ($child in $sequences[$name].Split(' ')) {
      $ranks[$child] = $i++
    }
    foreach ($parent in $Doc.SelectNodes("//w:$name", $nsm)) {
      $children = @($parent.ChildNodes | Where-Object { $_.NamespaceURI -eq $wNs -and $ranks.ContainsKey($_.LocalName) })
      $ordered = @($children | Sort-Object { $ranks[$_.LocalName] })
      for ($i = 0; $i -lt $children.Count; $i++) {
        if ($children[$i] -eq $ordered[$i]) { continue }
        # Swap slots without discarding whitespace or markup compatibility children.
        $j = [Array]::IndexOf($children, $ordered[$i])
        $marker = $Doc.CreateComment('')
        [void]$parent.ReplaceChild($marker, $children[$i])
        [void]$parent.ReplaceChild($children[$i], $children[$j])
        [void]$parent.ReplaceChild($children[$j], $marker)
        $children[$j] = $children[$i]
        $children[$i] = $ordered[$i]
      }
    }
  }
}

function Set-ModernWordCompatibilityMode {
  param([string]$PackageRoot)

  $settingsPath = Join-Path $PackageRoot 'word\settings.xml'
  if (-not (Test-Path -LiteralPath $settingsPath)) {
    return 'missing-settings'
  }

  $settingsText = Get-Content -Raw -Encoding UTF8 -LiteralPath $settingsPath
  $pattern = '(<w:compatSetting\b(?=[^>]*\bw:name="compatibilityMode")[^>]*\bw:val=")([^"]*)(")'
  $match = [regex]::Match($settingsText, $pattern)
  if ($match.Success) {
    $previous = $match.Groups[2].Value
    $settingsText = [regex]::Replace($settingsText, $pattern, '${1}15${3}', 1)
    Set-Content -LiteralPath $settingsPath -Value $settingsText -Encoding UTF8 -NoNewline
    return "$previous-to-15"
  }

  $insert = '<w:compatSetting w:name="compatibilityMode" w:uri="http://schemas.microsoft.com/office/word" w:val="15"/>'
  if ($settingsText -match '</w:compat>') {
    $settingsText = $settingsText -replace '</w:compat>', "$insert</w:compat>"
  } else {
    $settingsText = $settingsText -replace '</w:settings>', "<w:compat>$insert</w:compat></w:settings>"
  }
  Set-Content -LiteralPath $settingsPath -Value $settingsText -Encoding UTF8 -NoNewline
  return 'set-to-15'
}

if ([string]::IsNullOrWhiteSpace($WorkspaceRoot)) {
  $WorkspaceRoot = Resolve-WorkspaceRoot -StartPath '.'
  if ($null -eq $WorkspaceRoot) {
    $WorkspaceRoot = (Resolve-Path '.').Path
  }
} else {
  $WorkspaceRoot = (Resolve-Path $WorkspaceRoot).Path
}

$projectYaml = Join-Path $WorkspaceRoot '.codex\project.yaml'

$projectSource = Get-YamlValue -YamlPath $projectYaml -Key 'current_pandoc_manuscript'
if (-not $projectSource) {
  $projectSource = Get-YamlValue -YamlPath $projectYaml -Key 'source_of_truth'
}
$projectReference = Get-YamlValue -YamlPath $projectYaml -Key 'reference_docx'
$projectBibliography = Get-YamlValue -YamlPath $projectYaml -Key 'bibliography'
$projectFilter = Get-YamlValue -YamlPath $projectYaml -Key 'docx_blank_line_filter'

$sourceCandidate = $projectSource
if (-not [string]::IsNullOrWhiteSpace($SourcePath)) {
  $sourceCandidate = $SourcePath
}

$referenceCandidate = $projectReference
if (-not [string]::IsNullOrWhiteSpace($ReferenceDocPath)) {
  $referenceCandidate = $ReferenceDocPath
}
if ([string]::IsNullOrWhiteSpace($referenceCandidate) -and (Test-Path -LiteralPath $bundledReference)) {
  $referenceCandidate = $bundledReference
}

$bibliographyCandidate = $projectBibliography
if (-not [string]::IsNullOrWhiteSpace($BibliographyPath)) {
  $bibliographyCandidate = $BibliographyPath
}

$filterCandidate = $projectFilter
if (-not [string]::IsNullOrWhiteSpace($LuaFilterPath)) {
  $filterCandidate = $LuaFilterPath
}
if ([string]::IsNullOrWhiteSpace($filterCandidate) -and (Test-Path -LiteralPath $bundledFilter)) {
  $filterCandidate = $bundledFilter
}

$resolvedSource = Resolve-ProjectPath -Root $WorkspaceRoot -RelativePath $sourceCandidate
$resolvedReference = Resolve-ProjectPath -Root $WorkspaceRoot -RelativePath $referenceCandidate
$resolvedBibliography = Resolve-ProjectPath -Root $WorkspaceRoot -RelativePath $bibliographyCandidate
$resolvedFilter = Resolve-ProjectPath -Root $WorkspaceRoot -RelativePath $filterCandidate

if (-not $resolvedSource -or -not (Test-Path -LiteralPath $resolvedSource)) {
  throw "Could not resolve SourcePath."
}
if (-not $resolvedReference -or -not (Test-Path -LiteralPath $resolvedReference)) {
  throw "Could not resolve ReferenceDocPath."
}
if (-not $resolvedFilter -or -not (Test-Path -LiteralPath $resolvedFilter)) {
  throw "Could not resolve LuaFilterPath."
}

$minimalLayout = [System.IO.Path]::GetFileName($resolvedReference) -ne 'legacy_thesis_reference.docx'
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
  $sourceBase = [System.IO.Path]::GetFileNameWithoutExtension($resolvedSource)
  $OutputPath = Join-Path $WorkspaceRoot ("output\submission\docx\{0}.docx" -f $sourceBase)
} else {
  $OutputPath = Resolve-ProjectPath -Root $WorkspaceRoot -RelativePath $OutputPath
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$tempRoot = [System.IO.Path]::GetFullPath($env:TEMP)
$tempDir = Join-Path $tempRoot ('md_to_docx_' + [guid]::NewGuid().ToString('N'))
$packagePath = Join-Path $tempDir 'package'
$rendered = Join-Path $tempDir 'pandoc.docx'
$publishPath = $null

try {
  New-Item -ItemType Directory -Path $tempDir | Out-Null
  $prepared = Prepare-MarkdownForPandoc -SourcePath $resolvedSource -WorkspaceRoot $WorkspaceRoot -TempDir $tempDir
  foreach ($fix in $prepared.Fixes) { Write-Host "[preflight/fix] $fix" }
  foreach ($warning in $prepared.Warnings) { Write-Warning $warning }

  $sourceDir = [System.IO.Path]::GetDirectoryName($resolvedSource)
  $resourcePath = (@($WorkspaceRoot, $sourceDir) | Select-Object -Unique) -join [System.IO.Path]::PathSeparator
  $pandocArgs = @(
    $prepared.Path
    '--from', 'markdown+pipe_tables+raw_attribute+grid_tables'
    '--to', 'docx'
    '--standalone'
    '--citeproc'
    "--resource-path=$resourcePath"
    "--reference-doc=$resolvedReference"
    "--lua-filter=$resolvedFilter"
    '--output', $rendered
  )
  if ($resolvedBibliography -and (Test-Path -LiteralPath $resolvedBibliography)) {
    $pandocArgs += "--bibliography=$resolvedBibliography"
  }
  & pandoc @pandocArgs
  if ($LASTEXITCODE -ne 0) { throw "Pandoc export failed (exit code $LASTEXITCODE)." }

  [System.IO.Compression.ZipFile]::ExtractToDirectory($rendered, $packagePath)
  $documentPath = Join-Path $packagePath 'word\document.xml'
  [xml]$doc = Get-Content -Raw -Encoding UTF8 -LiteralPath $documentPath
  $nsm = New-Object System.Xml.XmlNamespaceManager($doc.NameTable)
  $nsm.AddNamespace('w', $wNs)
  $nsm.AddNamespace('m', 'http://schemas.openxmlformats.org/officeDocument/2006/math')
  $nsm.AddNamespace('wp', 'http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing')
  $nsm.AddNamespace('pic', 'http://schemas.openxmlformats.org/drawingml/2006/picture')
  $nsm.AddNamespace('a', 'http://schemas.openxmlformats.org/drawingml/2006/main')

  $explicitDrawings = Restore-ImageMetadata $doc $prepared
  $tables = $doc.SelectNodes('//w:tbl', $nsm)
  foreach ($table in $tables) { Set-AcademicTable $table $minimalLayout }
  if ($minimalLayout) {
    $headings = Convert-HeadingsToMinimalBody $doc
    Set-MinimalBodyLayout $doc $headings $explicitDrawings
    foreach ($p in $doc.SelectNodes('//w:tc//w:p', $nsm)) {
      [void](Set-MinimalParagraph $p 'left' -KeepAlignment)
    }
  }
  Set-OoxmlPropertyOrder $doc
  $doc.Save($documentPath)
  $compatibilityMode = Set-ModernWordCompatibilityMode -PackageRoot $packagePath

  $outputDir = [System.IO.Path]::GetDirectoryName($OutputPath)
  [void][System.IO.Directory]::CreateDirectory($outputDir)
  $publishPath = Join-Path $outputDir ('.md_to_docx_' + [guid]::NewGuid().ToString('N') + '.tmp')
  $zip = [System.IO.Compression.ZipFile]::Open($publishPath, [System.IO.Compression.ZipArchiveMode]::Create)
  try {
    foreach ($file in Get-ChildItem -LiteralPath $packagePath -Recurse -File) {
      $entry = $file.FullName.Substring($packagePath.Length + 1).Replace('\', '/')
      [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $entry)
    }
  } finally {
    $zip.Dispose()
  }
  if (Test-Path -LiteralPath $OutputPath) {
    [System.IO.File]::Replace($publishPath, $OutputPath, [NullString]::Value)
  } else {
    [System.IO.File]::Move($publishPath, $OutputPath)
  }

  Write-Host "Built $OutputPath"
  Write-Host "Styled tables: $($tables.Count)"
  if ($minimalLayout) { Write-Host "Converted headings to minimal body text: $($headings.Count)" }
  Write-Host "Word compatibility mode: $compatibilityMode"
} finally {
  if ($publishPath -and (Test-Path -LiteralPath $publishPath)) {
    Remove-Item -LiteralPath $publishPath -Force
  }
  if ((Split-Path -Parent ([System.IO.Path]::GetFullPath($tempDir))) -eq $tempRoot.TrimEnd('\', '/') -and
      (Test-Path -LiteralPath $tempDir)) {
    Remove-Item -LiteralPath $tempDir -Recurse -Force
  }
}
