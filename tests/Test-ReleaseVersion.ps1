$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot '../scripts/Set-ReleaseVersion.ps1'
$root = Join-Path ([System.IO.Path]::GetTempPath()) ("teams-release-test-" + [Guid]::NewGuid().ToString('N'))

function Expect-Failure([string]$tag, [string]$message, [string]$packageDirectory = '') {
    try { & $script -Tag $tag -PackageDirectory $packageDirectory }
    catch {
        if ($_.Exception.Message -like "*$message*") { return }
        throw
    }
    throw "Expected '$tag' to fail: $message"
}

try {
    New-Item -ItemType Directory -Path $root | Out-Null
    Push-Location $root
    git init --quiet
    git -c commit.gpgsign=false -c user.name=Test -c user.email=test@example.invalid commit --quiet --allow-empty -m first
    git tag 0.2
    git tag v0.2
    git -c tag.gpgsign=false -c user.name=Test -c user.email=test@example.invalid tag -a v1.2.3 -m test
    if ($LASTEXITCODE -ne 0) { throw 'Failed to create test tags.' }
    foreach ($case in @(@('0.2', '0.2.0'), @('v0.2', '0.2.0'), @('v1.2.3', '1.2.3'))) {
        $actual = & $script -Tag $case[0]
        if ($actual -cne $case[1]) { throw "Unexpected version '$actual' for '$($case[0])'." }
    }
    Expect-Failure '0.02' 'Invalid release tag'
    Expect-Failure '0.2-preview' 'Invalid release tag'
    Expect-Failure "0.2`n" 'Invalid release tag'
    Expect-Failure '2147483648.2' 'too large'
    if ((& $script -Tag '0.3') -cne '0.3.0') { throw 'A new release tag should be accepted.' }
    if ($LASTEXITCODE -ne 0) { throw 'A new release tag left a failing native exit status.' }

    $package = Join-Path $root 'package'
    New-Item -ItemType Directory -Path (Join-Path $package 'metadata') | Out-Null
    $files = @((Join-Path $package 'LoupedeckPackage.yaml'), (Join-Path $package 'metadata/LoupedeckPackage.yaml'))
    foreach ($file in $files) { Set-Content -LiteralPath $file -Value "name: Teams`nversion: 1.0.0`n" -NoNewline }
    & $script -Tag '0.3' -PackageDirectory $package | Out-Null
    foreach ($file in $files) {
        if ((Get-Content -LiteralPath $file -Raw) -cne "name: Teams`nversion: 0.3.0`n") {
            throw "Incorrect package version for a new tag in $file."
        }
    }
    & $script -Tag '0.2' -PackageDirectory $package | Out-Null
    foreach ($file in $files) {
        if ((Get-Content -LiteralPath $file -Raw) -cne "name: Teams`nversion: 0.2.0`n") {
            throw "Incorrect package version in $file."
        }
    }
    Set-Content -LiteralPath $files[0] -Value "version: 8.0.0`n" -NoNewline
    Set-Content -LiteralPath $files[1] -Value "name: Teams`n"
    Expect-Failure '0.2' 'Expected exactly one package version' $package
    if ((Get-Content -LiteralPath $files[0] -Raw) -cne "version: 8.0.0`n") {
        throw 'Package metadata was changed despite validation failure.'
    }
    git -c commit.gpgsign=false -c user.name=Test -c user.email=test@example.invalid commit --quiet --allow-empty -m second
    if ($LASTEXITCODE -ne 0) { throw 'Failed to create the second test commit.' }
    Expect-Failure '0.2' 'must point to the selected commit'
    Write-Output 'Release version checks passed.'
}
finally {
    Pop-Location
    if (Test-Path -LiteralPath $root) { Remove-Item -LiteralPath $root -Recurse -Force }
}
