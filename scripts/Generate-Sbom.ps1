[CmdletBinding()]
param(
    [string]$Configuration = "Release",
    [string]$LogiPluginServiceDir = (Join-Path $env:ProgramFiles "Logi\LogiPluginService")
)

$ErrorActionPreference = "Stop"

$repositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$projectPath = Join-Path $repositoryRoot "src\MicrosoftTeamsPlugin\MicrosoftTeamsPlugin.csproj"
$intermediatePath = Join-Path $repositoryRoot "src\obj"
$projectAssetsPath = Join-Path $intermediatePath "project.assets.json"
$outputPath = Join-Path $repositoryRoot "bin\$Configuration\bin"
$projectDepsPath = Join-Path $outputPath "UlfwuestefeldTeamsPlugin.deps.json"
$hostDepsPath = Join-Path $LogiPluginServiceDir "LogiPluginService.deps.json"
$pluginAssemblyPath = Join-Path $outputPath "UlfwuestefeldTeamsPlugin.dll"
$bomPath = Join-Path $repositoryRoot "sbom.json"

if (-not (Test-Path $projectDepsPath) -or -not (Test-Path $pluginAssemblyPath)) {
    throw "Build the $Configuration configuration before generating the SBOM."
}
if (-not (Test-Path $projectAssetsPath)) {
    throw "The project assets file was not found at '$projectAssetsPath'. Build the project before generating the SBOM."
}
if (-not (Test-Path $hostDepsPath)) {
    throw "The Logi Plugin Service dependency manifest was not found at '$hostDepsPath'."
}

$temporaryDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ("teams-sbom-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $temporaryDirectory | Out-Null
$toolIntermediateRoot = Join-Path $temporaryDirectory "tool-intermediate"
$toolAssetsDirectory = Join-Path $toolIntermediateRoot "obj\MicrosoftTeamsPlugin"
New-Item -ItemType Directory -Path $toolAssetsDirectory -Force | Out-Null
Copy-Item -LiteralPath $projectAssetsPath -Destination (Join-Path $toolAssetsDirectory "project.assets.json")

try {
    & dotnet CycloneDX $projectPath `
        --output $temporaryDirectory `
        --filename base-bom.json `
        --output-format Json `
        --disable-package-restore `
        --base-intermediate-output-path $toolIntermediateRoot `
        --set-name UlfwuestefeldTeams `
        --set-version 1.0.0
    if ($LASTEXITCODE -ne 0) {
        throw "CycloneDX failed to analyze the project."
    }

    $bom = Get-Content (Join-Path $temporaryDirectory "base-bom.json") -Raw | ConvertFrom-Json
    $projectDeps = Get-Content $projectDepsPath -Raw | ConvertFrom-Json
    $hostDeps = Get-Content $hostDepsPath -Raw | ConvertFrom-Json
    $hostLibraries = @{}

    foreach ($library in $hostDeps.libraries.PSObject.Properties) {
        $parts = $library.Name -split "/", 2
        if ($parts.Count -eq 2) {
            $hostLibraries[$parts[0].ToLowerInvariant()] = [pscustomobject]@{
                Name = $parts[0]
                Version = $parts[1]
                Type = $library.Value.type
            }
        }
    }

    $knownLicenses = @{
        "excss" = "MIT"
        "newtonsoft.json" = "MIT"
        "skiasharp" = "MIT"
        "shimskiasharp" = "MIT"
        "svg.custom" = "MS-PL"
        "svg.model" = "MIT"
        "svg.skia" = "MIT"
        "yamldotnet" = "MIT"
    }
    $projectUrls = @{
        "excss" = "https://github.com/TylerBrinks/ExCSS"
        "newtonsoft.json" = "https://github.com/JamesNK/Newtonsoft.Json"
        "skiasharp" = "https://github.com/mono/SkiaSharp"
        "shimskiasharp" = "https://github.com/wieslawsoltes/Svg.Skia"
        "svg.custom" = "https://github.com/wieslawsoltes/Svg.Skia"
        "svg.model" = "https://github.com/wieslawsoltes/Svg.Skia"
        "svg.skia" = "https://github.com/wieslawsoltes/Svg.Skia"
        "yamldotnet" = "https://github.com/aaubry/YamlDotNet"
    }

    $components = @($bom.components)
    $componentRefs = @()
    foreach ($library in $projectDeps.libraries.PSObject.Properties) {
        if ($library.Value.type -ne "reference") {
            continue
        }

        $parts = $library.Name -split "/", 2
        if ($parts.Count -ne 2) {
            continue
        }

        $assemblyName = $parts[0]
        $assemblyPath = Join-Path $outputPath "$assemblyName.dll"
        if (-not (Test-Path $assemblyPath)) {
            throw "Resolved dependency '$assemblyName' is missing from the build output '$outputPath'."
        }

        $hash = (Get-FileHash $assemblyPath -Algorithm SHA256).Hash.ToLowerInvariant()
        $hostLibrary = $hostLibraries[$assemblyName.ToLowerInvariant()]
        $version = if ($hostLibrary -and $hostLibrary.Type -eq "package") {
            $hostLibrary.Version
        }
        else {
            $parts[1]
        }
        $packageKey = $assemblyName.ToLowerInvariant()
        $license = $knownLicenses[$packageKey]
        $reference = if ($hostLibrary -and $hostLibrary.Type -eq "package") {
            "pkg:nuget/$($hostLibrary.Name.ToLowerInvariant())@$version"
        }
        else {
            "urn:sha256:$hash"
        }

        $component = [ordered]@{
            type = "library"
            "bom-ref" = $reference
            name = $(if ($hostLibrary) { $hostLibrary.Name } else { $assemblyName })
            version = $version
            scope = "required"
            hashes = @(@{ alg = "SHA-256"; content = $hash })
            properties = @(@{
                name = "source"
                value = "Copy-local assembly from Logi Plugin Service build reference"
            })
        }
        if ($hostLibrary -and $hostLibrary.Type -eq "package") {
            $component.purl = $reference
        }
        if ($license) {
            $component.licenses = @(@{ license = @{ id = $license } })
        }
        if ($projectUrls.ContainsKey($packageKey)) {
            $component.externalReferences = @(@{
                type = "website"
                url = $projectUrls[$packageKey]
            })
        }

        if (-not ($components | Where-Object { $_.'bom-ref' -eq $reference })) {
            $components += [pscustomobject]$component
        }
        $componentRefs += $reference
    }

    if ($componentRefs.Count -eq 0) {
        throw "No copy-local SDK assemblies were found in '$outputPath'; refusing to write an incomplete SBOM."
    }

    $bom.components = $components
    $bom.metadata.component | Add-Member -MemberType NoteProperty -Name hashes -Value @() -Force
    $bom.metadata.component.hashes = @(@{
        alg = "SHA-256"
        content = (Get-FileHash $pluginAssemblyPath -Algorithm SHA256).Hash.ToLowerInvariant()
    })
    $bom.metadata.component | Add-Member -MemberType NoteProperty -Name licenses -Value @() -Force
    $bom.metadata.component.licenses = @(@{ license = @{ id = "MIT" } })

    $rootRef = $bom.metadata.component.'bom-ref'
    $rootDependency = $bom.dependencies | Where-Object { $_.ref -eq $rootRef } | Select-Object -First 1
    if (-not $rootDependency) {
        $rootDependency = [pscustomobject]@{ ref = $rootRef; dependsOn = @() }
        $bom.dependencies += $rootDependency
    }
    $rootDependency.dependsOn = @((@($rootDependency.dependsOn) + $componentRefs) | Sort-Object -Unique)
    foreach ($reference in $componentRefs) {
        if (-not ($bom.dependencies | Where-Object { $_.ref -eq $reference })) {
            $bom.dependencies += [pscustomobject]@{ ref = $reference; dependsOn = @() }
        }
    }

    $bom | ConvertTo-Json -Depth 100 | Set-Content -Path $bomPath -Encoding UTF8
    Write-Output "Wrote CycloneDX SBOM with $($componentRefs.Count) copy-local SDK assemblies to $bomPath"
}
finally {
    if (Test-Path $temporaryDirectory) {
        Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force
    }
}
