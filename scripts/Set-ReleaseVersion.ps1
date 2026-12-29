[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$Tag,
    [string]$PackageDirectory
)

$ErrorActionPreference = 'Stop'
if ($Tag -cnotmatch '\Av?(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(?:\.(0|[1-9][0-9]*))?\z') {
    throw "Invalid release tag '$Tag'. Use a version such as 0.2, v0.2 or v0.2.0."
}
$version = "$($Matches[1]).$($Matches[2])"
if ($Matches[3]) { $version += ".$($Matches[3])" } else { $version += '.0' }
$parsedVersion = [version]'0.0'
if (-not [version]::TryParse($version, [ref]$parsedVersion)) {
    throw "Release tag '$Tag' contains a version component that is too large."
}

git show-ref --verify --quiet "refs/tags/$Tag"
$tagStatus = $LASTEXITCODE
if ($tagStatus -gt 1) { throw "Cannot check release tag '$Tag'." }
if ($tagStatus -eq 0) {
    $tagCommit = git rev-parse --verify --quiet "refs/tags/${Tag}^{commit}"
    if ($LASTEXITCODE -ne 0) { throw "Release tag '$Tag' does not point to a commit." }
}
$headCommit = git rev-parse --verify HEAD
if ($LASTEXITCODE -ne 0) { throw 'Cannot determine the selected commit.' }
if ($tagStatus -eq 0 -and $tagCommit -cne $headCommit) {
    throw "Release tag '$Tag' must point to the selected commit."
}

if ($PackageDirectory) {
    $files = @(
        (Join-Path $PackageDirectory 'LoupedeckPackage.yaml'),
        (Join-Path $PackageDirectory 'metadata/LoupedeckPackage.yaml')
    )
    $pattern = '(?m)^version:[ \t]*\S+[ \t]*\r?$'
    $updates = foreach ($file in $files) {
        $content = Get-Content -LiteralPath $file -Raw
        if ([regex]::Matches($content, $pattern).Count -ne 1) {
            throw "Expected exactly one package version in $file."
        }
        [pscustomobject]@{
            Path = $file
            Content = [regex]::Replace($content, $pattern, "version: $version")
        }
    }
    foreach ($update in $updates) {
        Set-Content -LiteralPath $update.Path -Value $update.Content -NoNewline -Encoding utf8
    }
}

Write-Output $version
