<#
.SYNOPSIS
    Chuyen doi README.md thanh file Word docs/README-DuAn-Capstone.docx (chuan OpenXML, khong can Word/Pandoc/Python).
#>
param(
    [string]$InputPath = "README.md",
    [string]$OutputPath = "docs/README-DuAn-Capstone.docx"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Drawing

function Escape-Xml([string]$text) {
    if ($null -eq $text) { return "" }
    return [System.Security.SecurityElement]::Escape($text)
}

function Parse-InlineRuns([string]$line) {
    # Loai bo link markdown [text](url) -> text (url) hoac text
    $clean = [regex]::Replace($line, '\[([^\]]+)\]\(([^)]+)\)', '$1 ($2)')
    $runs = New-Object System.Collections.ArrayList

    # Tach **bold**, `code`, *italic*
    $pattern = '(\*\*[^*]+\*\*|`[^`]+`|\*[^*]+\*)'
    $parts = [regex]::Split($clean, $pattern)
    foreach ($p in $parts) {
        if ([string]::IsNullOrEmpty($p)) { continue }
        if ($p.StartsWith('**') -and $p.EndsWith('**') -and $p.Length -gt 4) {
            [void]$runs.Add(@{ Text = $p.Substring(2, $p.Length - 4); Bold = $true; Italic = $false; Code = $false })
        }
        elseif ($p.StartsWith('`') -and $p.EndsWith('`') -and $p.Length -gt 2) {
            [void]$runs.Add(@{ Text = $p.Substring(1, $p.Length - 2); Bold = $false; Italic = $false; Code = $true })
        }
        elseif ($p.StartsWith('*') -and $p.EndsWith('*') -and $p.Length -gt 2) {
            [void]$runs.Add(@{ Text = $p.Substring(1, $p.Length - 2); Bold = $false; Italic = $true; Code = $false })
        }
        else {
            [void]$runs.Add(@{ Text = $p; Bold = $false; Italic = $false; Code = $false })
        }
    }
    return $runs
}

function Build-RunsXml($runs, [int]$sizeHalfPt = 22, [string]$colorHex = "1F2937") {
    $sb = New-Object System.Text.StringBuilder
    foreach ($r in $runs) {
        $txt = Escape-Xml $r.Text
        $font = if ($r.Code) { "Consolas" } else { "Calibri" }
        $bXml = if ($r.Bold) { "<w:b/>" } else { "" }
        $iXml = if ($r.Italic) { "<w:i/>" } else { "" }
        $shdXml = if ($r.Code) { '<w:shd w:val="clear" w:color="auto" w:fill="F3F4F6"/>' } else { "" }
        [void]$sb.Append("<w:r><w:rPr><w:rFonts w:ascii=`"$font`" w:hAnsi=`"$font`" w:cs=`"$font`"/>$bXml$iXml<w:color w:val=`"$colorHex`"/><w:sz w:val=`"$sizeHalfPt`"/><w:szCs w:val=`"$sizeHalfPt`"/>$shdXml</w:rPr><w:t xml:space=`"preserve`">$txt</w:t></w:r>")
    }
    return $sb.ToString()
}

$repoRoot = (Get-Location).Path
$fullInput = Join-Path $repoRoot $InputPath
$fullOutput = Join-Path $repoRoot $OutputPath
$outDir = Split-Path $fullOutput -Parent
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }

$lines = [System.IO.File]::ReadAllLines($fullInput, [System.Text.Encoding]::UTF8)

$bodyXml = New-Object System.Text.StringBuilder
$mediaList = New-Object System.Collections.ArrayList
$relIdCounter = 2 # rId1 dung cho styles.xml

$inCode = $false
$codeLines = New-Object System.Collections.ArrayList
$inTable = $false
$tableRows = New-Object System.Collections.ArrayList

function Flush-Code($sb, $cLines) {
    if ($cLines.Count -eq 0) { return }
    [void]$sb.Append('<w:tbl><w:tblPr><w:tblW w:w="9638" w:type="dxa"/><w:tblBorders><w:top w:val="single" w:sz="4" w:space="0" w:color="D1D5DB"/><w:left w:val="single" w:sz="12" w:space="0" w:color="9CA3AF"/><w:bottom w:val="single" w:sz="4" w:space="0" w:color="D1D5DB"/><w:right w:val="single" w:sz="4" w:space="0" w:color="D1D5DB"/></w:tblBorders><w:shd w:val="clear" w:color="auto" w:fill="F3F4F6"/></w:tblPr><w:tr><w:tc><w:tcPr><w:tcMar><w:top w:w="100" w:type="dxa"/><w:left w:w="140" w:type="dxa"/><w:bottom w:w="100" w:type="dxa"/><w:right w:w="140" w:type="dxa"/></w:tcMar></w:tcPr>')
    foreach ($cl in $cLines) {
        $esc = Escape-Xml $cl
        [void]$sb.Append("<w:p><w:pPr><w:spacing w:before=`"0`" w:after=`"40`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Consolas`" w:hAnsi=`"Consolas`" w:cs=`"Consolas`"/><w:sz w:val=`"18`"/><w:szCs w:val=`"18`"/><w:color w:val=`"111827`"/></w:rPr><w:t xml:space=`"preserve`">$esc</w:t></w:r></w:p>")
    }
    [void]$sb.Append('</w:tc></w:tr></w:tbl><w:p><w:pPr><w:spacing w:before="0" w:after="80"/></w:pPr></w:p>')
    $cLines.Clear()
}

function Flush-Table($sb, $tRows) {
    if ($tRows.Count -eq 0) { return }
    [void]$sb.Append('<w:tbl><w:tblPr><w:tblW w:w="9638" w:type="dxa"/><w:tblBorders><w:top w:val="single" w:sz="6" w:space="0" w:color="9CA3AF"/><w:left w:val="single" w:sz="6" w:space="0" w:color="9CA3AF"/><w:bottom w:val="single" w:sz="6" w:space="0" w:color="9CA3AF"/><w:right w:val="single" w:sz="6" w:space="0" w:color="9CA3AF"/><w:insideH w:val="single" w:sz="4" w:space="0" w:color="D1D5DB"/><w:insideV w:val="single" w:sz="4" w:space="0" w:color="D1D5DB"/></w:tblBorders></w:tblPr>')
    for ($rIdx = 0; $rIdx -lt $tRows.Count; $rIdx++) {
        $cells = $tRows[$rIdx]
        $isHeader = ($rIdx -eq 0)
        $bg = if ($isHeader) { '<w:shd w:val="clear" w:color="auto" w:fill="E5E7EB"/>' } else { "" }
        [void]$sb.Append('<w:tr>')
        foreach ($cell in $cells) {
            $runs = Parse-InlineRuns $cell.Trim()
            if ($isHeader) {
                foreach ($run in $runs) { $run.Bold = $true }
            }
            $rXml = Build-RunsXml $runs 20 "1F2937"
            [void]$sb.Append("<w:tc><w:tcPr>$bg<w:tcMar><w:top w:w=`"80`" w:type=`"dxa`"/><w:left w:w=`"100`" w:type=`"dxa`"/><w:bottom w:w=`"80`" w:type=`"dxa`"/><w:right w:w=`"100`" w:type=`"dxa`"/></w:tcMar></w:tcPr><w:p><w:pPr><w:spacing w:before=`"20`" w:after=`"20`"/></w:pPr>$rXml</w:p></w:tc>")
        }
        [void]$sb.Append('</w:tr>')
    }
    [void]$sb.Append('</w:tbl><w:p><w:pPr><w:spacing w:before="0" w:after="100"/></w:pPr></w:p>')
    $tRows.Clear()
}

foreach ($rawLine in $lines) {
    $line = $rawLine.TrimEnd()

    # Code block toggle
    if ($line.TrimStart().StartsWith('```')) {
        if ($inTable) { Flush-Table $bodyXml $tableRows; $inTable = $false }
        if ($inCode) {
            Flush-Code $bodyXml $codeLines
            $inCode = $false
        } else {
            $inCode = $true
        }
        continue
    }

    if ($inCode) {
        [void]$codeLines.Add($line)
        continue
    }

    # Table row
    if ($line.StartsWith('|') -and $line.EndsWith('|')) {
        # Bo qua dong separator |:---|
        if ($line -match '^\|[\s:\-\|]+\|$') { continue }
        $inTable = $true
        $cols = $line.Trim('|').Split('|')
        [void]$tableRows.Add($cols)
        continue
    }
    elseif ($inTable) {
        Flush-Table $bodyXml $tableRows
        $inTable = $false
    }

    if ([string]::IsNullOrWhiteSpace($line)) {
        continue
    }

    if ($line -eq '---') {
        [void]$bodyXml.Append('<w:p><w:pPr><w:pBdr><w:bottom w:val="single" w:sz="6" w:space="4" w:color="D1D5DB"/></w:pBdr><w:spacing w:before="80" w:after="120"/></w:pPr></w:p>')
        continue
    }

    # Badge CI
    if ($line -match '^\[!\[Tests\]') {
        $badgeText = Escape-Xml "Huy hieu CI: Tests - xem tren GitHub (https://github.com/lephuan586-del/SOF3091_LAB1_NHOM4_SD22301/actions/workflows/tests.yml)"
        [void]$bodyXml.Append("<w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"100`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`" w:cs=`"Calibri`"/><w:i/><w:color w:val=`"047857`"/><w:sz w:val=`"20`"/></w:rPr><w:t>$badgeText</w:t></w:r></w:p>")
        continue
    }

    # Image ![caption](screenshots/...)
    if ($line -match '^!\[([^\]]*)\]\(([^)]+)\)$') {
        $caption = $Matches[1]
        $imgRel = $Matches[2]
        $imgFull = Join-Path $repoRoot ($imgRel -replace '/', '\')
        if (Test-Path $imgFull) {
            $rId = "rId$relIdCounter"
            $relIdCounter++
            $imgName = [System.IO.Path]::GetFileName($imgFull)
            $ext = [System.IO.Path]::GetExtension($imgFull).TrimStart('.').ToLowerInvariant()
            $bmp = [System.Drawing.Image]::FromFile($imgFull)
            $maxWidthEmu = 5400000 # ~15cm tren A4
            $ratio = $bmp.Height / [double]$bmp.Width
            $cx = $maxWidthEmu
            $cy = [int64]($cx * $ratio)
            $bmp.Dispose()
            [void]$mediaList.Add(@{ rId = $rId; FullPath = $imgFull; Name = $imgName; Ext = $ext })
            $capEsc = Escape-Xml $caption
            $idNum = $relIdCounter
            [void]$bodyXml.Append("<w:p><w:pPr><w:jc w:val=`"center`"/><w:spacing w:before=`"100`" w:after=`"40`"/></w:pPr><w:r><w:drawing><wp:inline distT=`"0`" distB=`"0`" distL=`"0`" distR=`"0`"><wp:extent cx=`"$cx`" cy=`"$cy`"/><wp:docPr id=`"$idNum`" name=`"$capEsc`"/><a:graphic xmlns:a=`"http://schemas.openxmlformats.org/drawingml/2006/main`"><a:graphicData uri=`"http://schemas.openxmlformats.org/drawingml/2006/picture`"><pic:pic xmlns:pic=`"http://schemas.openxmlformats.org/drawingml/2006/picture`"><pic:nvPicPr><pic:cNvPr id=`"$idNum`" name=`"$imgName`"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed=`"$rId`"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x=`"0`" y=`"0`"/><a:ext cx=`"$cx`" cy=`"$cy`"/></a:xfrm><a:prstGeom prst=`"rect`"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>")
            [void]$bodyXml.Append("<w:p><w:pPr><w:jc w:val=`"center`"/><w:spacing w:before=`"0`" w:after=`"120`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`" w:cs=`"Calibri`"/><w:i/><w:color w:val=`"4B5563`"/><w:sz w:val=`"18`"/></w:rPr><w:t>$capEsc</w:t></w:r></w:p>")
        } else {
            $ph = Escape-Xml "[Chèn ảnh: $imgRel — $caption]"
            [void]$bodyXml.Append("<w:p><w:pPr><w:spacing w:before=`"60`" w:after=`"80`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`" w:cs=`"Calibri`"/><w:i/><w:color w:val=`"6B7280`"/><w:sz w:val=`"20`"/></w:rPr><w:t>$ph</w:t></w:r></w:p>")
        }
        continue
    }

    # Headings
    if ($line.StartsWith('# ')) {
        $t = Escape-Xml $line.Substring(2).Trim()
        [void]$bodyXml.Append("<w:p><w:pPr><w:pStyle w:val=`"Heading1`"/><w:spacing w:before=`"200`" w:after=`"100`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`" w:cs=`"Calibri`"/><w:b/><w:color w:val=`"111827`"/><w:sz w:val=`"36`"/></w:rPr><w:t>$t</w:t></w:r></w:p>")
        continue
    }
    if ($line.StartsWith('## ')) {
        $t = Escape-Xml $line.Substring(3).Trim()
        [void]$bodyXml.Append("<w:p><w:pPr><w:pStyle w:val=`"Heading2`"/><w:spacing w:before=`"180`" w:after=`"80`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`" w:cs=`"Calibri`"/><w:b/><w:color w:val=`"1E3A8A`"/><w:sz w:val=`"28`"/></w:rPr><w:t>$t</w:t></w:r></w:p>")
        continue
    }
    if ($line.StartsWith('### ')) {
        $t = Escape-Xml $line.Substring(4).Trim()
        [void]$bodyXml.Append("<w:p><w:pPr><w:pStyle w:val=`"Heading3`"/><w:spacing w:before=`"120`" w:after=`"60`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`" w:cs=`"Calibri`"/><w:b/><w:color w:val=`"374151`"/><w:sz w:val=`"24`"/></w:rPr><w:t>$t</w:t></w:r></w:p>")
        continue
    }

    # Bullet list
    if ($line -match '^(\s*)[-\*]\s+(.+)$') {
        $indent = [int]($Matches[1].Length / 2) * 360 + 360
        $runs = Parse-InlineRuns $Matches[2]
        $rXml = Build-RunsXml $runs 22 "1F2937"
        [void]$bodyXml.Append("<w:p><w:pPr><w:ind w:left=`"$indent`" w:hanging=`"240`"/><w:spacing w:before=`"20`" w:after=`"60`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`"/><w:sz w:val=`"22`"/></w:rPr><w:t xml:space=`"preserve`">•  </w:t></w:r>$rXml</w:p>")
        continue
    }

    # Numbered list
    if ($line -match '^(\s*)(\d+\.)\s+(.+)$') {
        $indent = [int]($Matches[1].Length / 2) * 360 + 360
        $num = $Matches[2]
        $runs = Parse-InlineRuns $Matches[3]
        $rXml = Build-RunsXml $runs 22 "1F2937"
        [void]$bodyXml.Append("<w:p><w:pPr><w:ind w:left=`"$indent`" w:hanging=`"280`"/><w:spacing w:before=`"20`" w:after=`"60`"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii=`"Calibri`" w:hAnsi=`"Calibri`"/><w:b/><w:sz w:val=`"22`"/></w:rPr><w:t xml:space=`"preserve`">$num </w:t></w:r>$rXml</w:p>")
        continue
    }

    # Normal paragraph
    $runs = Parse-InlineRuns $line
    $rXml = Build-RunsXml $runs 22 "1F2937"
    [void]$bodyXml.Append("<w:p><w:pPr><w:spacing w:before=`"40`" w:after=`"80`"/></w:pPr>$rXml</w:p>")
}

if ($inCode) { Flush-Code $bodyXml $codeLines }
if ($inTable) { Flush-Table $bodyXml $tableRows }

$documentXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
            xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
            xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">
  <w:body>
    $($bodyXml.ToString())
    <w:sectPr>
      <w:pgSz w:w="11906" w:h="16838"/>
      <w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="708" w:footer="708" w:gutter="0"/>
    </w:sectPr>
  </w:body>
</w:document>
"@

$stylesXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:style w:type="paragraph" w:default="1" w:styleId="Normal">
    <w:name w:val="Normal"/>
    <w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/><w:sz w:val="22"/></w:rPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/></w:style>
  <w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/></w:style>
  <w:style w:type="paragraph" w:styleId="Heading3"><w:name w:val="heading 3"/><w:basedOn w:val="Normal"/></w:style>
</w:styles>
"@

$relsRootXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>
"@

$docRelsSb = New-Object System.Text.StringBuilder
[void]$docRelsSb.Append('<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">')
[void]$docRelsSb.Append('<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>')
foreach ($m in $mediaList) {
    [void]$docRelsSb.Append("<Relationship Id=`"$($m.rId)`" Type=`"http://schemas.openxmlformats.org/officeDocument/2006/relationships/image`" Target=`"media/$($m.Name)`"/>")
}
[void]$docRelsSb.Append('</Relationships>')

$contentTypesXml = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Default Extension="png" ContentType="image/png"/>
  <Default Extension="jpg" ContentType="image/jpeg"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
</Types>
"@

$tmpDir = Join-Path $env:TEMP ("docx_build_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path "$tmpDir\_rels", "$tmpDir\word\_rels", "$tmpDir\word\media" | Out-Null

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText("$tmpDir\[Content_Types].xml", $contentTypesXml, $utf8NoBom)
[System.IO.File]::WriteAllText("$tmpDir\_rels\.rels", $relsRootXml, $utf8NoBom)
[System.IO.File]::WriteAllText("$tmpDir\word\document.xml", $documentXml, $utf8NoBom)
[System.IO.File]::WriteAllText("$tmpDir\word\styles.xml", $stylesXml, $utf8NoBom)
[System.IO.File]::WriteAllText("$tmpDir\word\_rels\document.xml.rels", $docRelsSb.ToString(), $utf8NoBom)

foreach ($m in $mediaList) {
    Copy-Item $m.FullPath "$tmpDir\word\media\$($m.Name)" -Force
}

if (Test-Path $fullOutput) { Remove-Item $fullOutput -Force }
$zipOut = [System.IO.Compression.ZipFile]::Open($fullOutput, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    function Add-ZipText($zipArchive, [string]$entryName, [string]$content, $enc) {
        $e = $zipArchive.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
        $sw = New-Object System.IO.StreamWriter($e.Open(), $enc)
        $sw.Write($content)
        $sw.Close()
    }
    Add-ZipText $zipOut "[Content_Types].xml" $contentTypesXml $utf8NoBom
    Add-ZipText $zipOut "_rels/.rels" $relsRootXml $utf8NoBom
    Add-ZipText $zipOut "word/document.xml" $documentXml $utf8NoBom
    Add-ZipText $zipOut "word/styles.xml" $stylesXml $utf8NoBom
    Add-ZipText $zipOut "word/_rels/document.xml.rels" $docRelsSb.ToString() $utf8NoBom
    foreach ($m in $mediaList) {
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zipOut, $m.FullPath, "word/media/$($m.Name)") | Out-Null
    }
} finally {
    $zipOut.Dispose()
}
Remove-Item $tmpDir -Recurse -Force

Write-Host "Da tao file Word: $fullOutput (nhung $($mediaList.Count) anh)"
