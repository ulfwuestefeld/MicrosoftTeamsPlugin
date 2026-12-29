# FOSS and third-party software inventory

## Project license

The project is distributed under the MIT License in [LICENSE](./LICENSE). This license applies to this repository's code; third-party software and assets remain under their respective terms.

## Known dependencies

The plugin project has no `PackageReference` entries. However, the SDK assembly reference resolves copy-local dependencies from the installed Logi Plugin Service; these libraries are bundled with the build output and are included in the SBOM. Versions below are those resolved from Logi Plugin Service 6.4.2.3414 on the development machine. Latest stable versions were checked against NuGet on 2026-10-05.

| Component | Version / source | License status | Notes |
|---|---|---|---|
| MSTeams | 1.0.0 | MIT | Custom plugin in this repository; assembly is `MSTeamsPlugin.dll` |
| .NET | 10.0 target framework | MIT | Runtime/framework supplied by the host environment; no standalone runtime is bundled |
| `PluginApi.dll` | 6.4.2.3414 | Logitech terms; FOSS status not asserted | Direct reference to the installed host API |
| `LogiEventTracing.dll` | 6.4.2.3414 | Logitech terms; FOSS status not asserted | Host-provided runtime dependency |
| `websocket-sharp.dll` | 6.4.2.3414 | License not established from the installed host | Host-provided runtime dependency; do not infer a license from the upstream project name |
| ExCSS | 4.2.3; latest 4.3.2 | MIT | SDK-provided dependency |
| Newtonsoft.Json | 13.0.3; latest 13.0.4 | MIT | SDK-provided dependency |
| SkiaSharp | 2.88.8; latest 4.153.1 | MIT | SDK-provided dependency; major-version difference means no independent bump |
| ShimSkiaSharp | 2.0.0; latest 5.2.3 | MIT | SDK-provided dependency; version aligned with the host's SVG stack |
| Svg.Custom | 2.0.0; latest 5.2.3 | MS-PL | SDK-provided dependency; license is not MIT |
| Svg.Model | 2.0.0; latest 5.2.3 | MIT | SDK-provided dependency |
| Svg.Skia | 2.0.0; latest 5.2.3 | MIT | SDK-provided dependency |
| YamlDotNet | 16.3.0; latest 18.1.0 | MIT | SDK-provided dependency |

NuGet licenses were checked from package metadata; SkiaSharp's MIT license was checked in its [upstream 2.88.8 license](https://github.com/mono/SkiaSharp/blob/release/2.88.8/LICENSE.md). NuGet's latest-version lookup is informational: these are not project-owned package references and must not be upgraded independently of Logitech's tested Plugin API/runtime dependency set. Use an updated Logitech host/SDK first, then rebuild and re-test.

The historical YamlDotNet 16.3.0 listed above is affected by [GHSA-r5w3-c3gf-w53h](https://github.com/advisories/GHSA-r5w3-c3gf-w53h); versions 18.1.2 and later fix it. The current installed host version and an exploitable YAML input path have not been verified. The manual release workflow rejects a packaged YamlDotNet older than 18.1.2 or one whose version cannot be verified against the host; see the README for its limits.

The `.afdesign` source icons and bundled PNG icons are retained from the repository. Their individual author/license provenance is not expressed in the package metadata, so do not infer a separate FOSS license for those assets from the project's MIT license alone.

## SBOM

[`sbom.json`](./sbom.json) is a CycloneDX JSON SBOM combining the project graph with copy-local assemblies and hashes from the Release output. Logitech-supplied DLLs are identified as host components; license fields are left absent where the installed files do not provide license evidence. The BOM does not inventory source artwork. Regenerate after rebuilding when target frameworks, assembly references, or host SDK dependencies change.
