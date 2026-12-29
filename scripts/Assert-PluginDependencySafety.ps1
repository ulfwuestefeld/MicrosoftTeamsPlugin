[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$OutputDirectory,
    [Parameter(Mandatory)]
    [string]$HostDirectory
)

$ErrorActionPreference = 'Stop'
$packagedYaml = Join-Path $OutputDirectory 'YamlDotNet.dll'
if (-not (Test-Path -LiteralPath $packagedYaml)) {
    return
}

$hostYaml = Join-Path $HostDirectory 'YamlDotNet.dll'
$hostManifest = Join-Path $HostDirectory 'LogiPluginService.deps.json'
if (-not (Test-Path -LiteralPath $hostYaml) -or -not (Test-Path -LiteralPath $hostManifest)) {
    throw 'Cannot verify the packaged YamlDotNet against the installed Logi Plugin Service.'
}
if ((Get-FileHash -LiteralPath $packagedYaml -Algorithm SHA256).Hash -cne
    (Get-FileHash -LiteralPath $hostYaml -Algorithm SHA256).Hash) {
    throw 'The packaged YamlDotNet does not match the installed Logi Plugin Service.'
}

$libraries = (Get-Content -LiteralPath $hostManifest -Raw | ConvertFrom-Json).libraries.PSObject.Properties
$yamlLibraries = @($libraries | Where-Object { $_.Name -match '^YamlDotNet/' -and $_.Value.type -eq 'package' })
if ($yamlLibraries.Count -ne 1) {
    throw 'Cannot determine a stable YamlDotNet package version from the Logi Plugin Service manifest.'
}
$yamlVersion = [version]'0.0'
$yamlVersionText = $yamlLibraries[0].Name.Substring('YamlDotNet/'.Length)
if (-not [version]::TryParse($yamlVersionText, [ref]$yamlVersion)) {
    throw "Cannot verify YamlDotNet package version '$yamlVersionText'."
}
if ($yamlVersion -lt [version]'18.1.2') {
    throw "Packaged $($yamlLibraries[0].Name) is affected by GHSA-r5w3-c3gf-w53h. Update the Logitech host/SDK before packaging."
}
