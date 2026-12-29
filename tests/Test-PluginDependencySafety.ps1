$ErrorActionPreference = 'Stop'
$check = Join-Path $PSScriptRoot '../scripts/Assert-PluginDependencySafety.ps1'
$root = Join-Path ([System.IO.Path]::GetTempPath()) ("teams-sdk-check-" + [Guid]::NewGuid().ToString('N'))
$output = Join-Path $root 'output'
$hostDir = Join-Path $root 'host'
$hostYaml = Join-Path $hostDir 'YamlDotNet.dll'
$packagedYaml = Join-Path $output 'YamlDotNet.dll'
$manifest = Join-Path $hostDir 'LogiPluginService.deps.json'

function Set-HostManifest([string]$version) {
    @{ libraries = @{ "YamlDotNet/$version" = @{ type = 'package' } } } |
        ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $manifest
}

function Expect-Failure([string]$message) {
    try {
        & $check -OutputDirectory $output -HostDirectory $hostDir
    }
    catch {
        if ($_.Exception.Message -like "*$message*") { return }
        throw
    }
    throw "Expected dependency check to fail: $message"
}

try {
    New-Item -ItemType Directory -Path $output, $hostDir | Out-Null
    & $check -OutputDirectory $output -HostDirectory $hostDir

    Set-Content -LiteralPath $packagedYaml -Value 'assembly'
    Expect-Failure 'Cannot verify the packaged YamlDotNet'
    Set-Content -LiteralPath $hostYaml -Value 'assembly'
    Set-HostManifest '16.3.0'
    Expect-Failure 'GHSA-r5w3-c3gf-w53h'
    Set-HostManifest '18.1.2'
    & $check -OutputDirectory $output -HostDirectory $hostDir
    Set-HostManifest '18.1.2-preview'
    Expect-Failure 'Cannot verify YamlDotNet package version'
    Set-HostManifest '18.1.2'
    Set-Content -LiteralPath $packagedYaml -Value 'different assembly'
    Expect-Failure 'does not match'

    Write-Output 'SDK dependency safety checks passed.'
}
finally {
    if (Test-Path -LiteralPath $root) {
        Remove-Item -LiteralPath $root -Recurse -Force
    }
}
