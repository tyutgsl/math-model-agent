[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^(zh|en)[/\\][a-z0-9-]+$')]
    [string]$TemplateKey,

    [Parameter(Mandatory = $true)]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$skillDir = Split-Path -Parent $PSScriptRoot
$normalizedKey = $TemplateKey.Replace('\', '/').Trim('/')
$keyParts = $normalizedKey.Split('/', 2)
$language = $keyParts[0]
$templateName = $keyParts[1]
$templateDir = Join-Path $skillDir "templates/$language/$templateName"
$isLatex = $templateName.EndsWith('-latex')
$entryName = if ($isLatex) { 'main.tex' } else { 'main.typ' }
$styleName = if ($isLatex) { 'jindibei-style.tex' } else { 'jindibei-style.typ' }
$entryPath = Join-Path $templateDir $entryName
$destinationPath = [System.IO.Path]::GetFullPath($Destination)

if (-not (Test-Path -LiteralPath $entryPath -PathType Leaf)) {
    throw "Template entry not found: $entryPath"
}
if (Test-Path -LiteralPath $destinationPath) {
    throw "Destination must not already exist: $destinationPath"
}

$destinationParent = Split-Path -Parent $destinationPath
if (-not (Test-Path -LiteralPath $destinationParent -PathType Container)) {
    New-Item -ItemType Directory -Path $destinationParent -Force | Out-Null
}

Copy-Item -LiteralPath $templateDir -Destination $destinationPath -Recurse

if ($language -eq 'zh') {
    $authoritativeStyle = Join-Path $skillDir "templates/zh/_shared/$styleName"
    if (-not (Test-Path -LiteralPath $authoritativeStyle -PathType Leaf)) {
        throw "Authoritative style not found: $authoritativeStyle"
    }
    $copiedStyle = Join-Path $destinationPath $styleName
    Copy-Item -LiteralPath $authoritativeStyle -Destination $copiedStyle
    $sourceHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $authoritativeStyle).Hash
    $copiedHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $copiedStyle).Hash
    if ($sourceHash -ne $copiedHash) {
        throw "Injected style hash mismatch: $copiedStyle"
    }
}

$sourceFiles = Get-ChildItem -LiteralPath $templateDir -Recurse -File
foreach ($sourceFile in $sourceFiles) {
    $relativePath = [System.IO.Path]::GetRelativePath($templateDir, $sourceFile.FullName)
    $copiedFile = Join-Path $destinationPath $relativePath
    if (-not (Test-Path -LiteralPath $copiedFile -PathType Leaf)) {
        throw "Competition-specific asset was not copied: $relativePath"
    }
}

$copiedEntry = Join-Path $destinationPath $entryName
if (-not (Test-Path -LiteralPath $copiedEntry -PathType Leaf)) {
    throw "Copied template entry not found: $copiedEntry"
}

[pscustomobject]@{
    TemplateKey = $normalizedKey
    Destination = $destinationPath
    Entry = $copiedEntry
    StyleSource = if ($language -eq 'zh') { "templates/zh/_shared/$styleName" } else { $null }
    CompetitionAssetCount = $sourceFiles.Count
} | ConvertTo-Json -Depth 3
