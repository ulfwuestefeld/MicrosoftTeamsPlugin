# MicrosoftTeamsPlugin
Loupedeck / Logi Actions plugin for the Microsoft Teams desktop client.

- - -

## Build and install for development

This is a Windows application plugin built against the installed Logi Plugin Service API.

Prerequisites:

- .NET 10 SDK (the installed PluginApi 6.4.2 assembly references `System.Runtime` 10)
- Logitech Options+ or Loupedeck with Logi Plugin Service 6.4.2 or newer, compatible with the Plugin API used for the build
- Microsoft Teams desktop client

Build the solution:

```powershell
dotnet build .\src\MicrosoftTeamsPlugin.sln
```

The project references `PluginApi.dll` from `C:\Program Files\Logi\LogiPluginService\`. A successful build creates a development plugin link in the Logi Plugin Service plug-in directory and asks the service to reload the plugin. The plugin ID is `UlfwuestefeldTeams`, separate from Logitech's `MicrosoftTeams` and the earlier `MSTeams` build. Existing assignments to the old plugin ID must be reassigned; the old plugin and its settings are not removed. If the plugin does not appear, restart Logi Plugin Service and inspect its plugin logs.

Create and validate a distributable package:

```powershell
logiplugintool pack .\bin\Release\ .\UlfwuestefeldTeams_1.0.0.lplug4
logiplugintool verify .\UlfwuestefeldTeams_1.0.0.lplug4
```

Build Release before packaging. If the installed Plugin API is newer than 6.4.2, update `minimumLoupedeckVersion` in both output copies of `LoupedeckPackage.yaml` to match it before packaging. The plugin package targets Windows and devices in the Loupedeck CT family.
The root `MicrosoftTeams.lp5` is a Loupedeck `Profile5` profile, not a plugin binary. The current `plugin4` build and `.lplug4` packaging flow do not use it, but retain it if you want to preserve or import that saved profile.

## Actions and limitations

The plugin dispatches Teams keyboard shortcuts through the supported Actions SDK application integration. The shortcuts are client-defined; review Teams' current shortcut list and test with the current client before relying on them. The local button icons are static: the plugin has no supported Teams client-state API, so it does not claim to know whether the microphone, camera, hand, or sharing state actually changed.

Camera, microphone and raised hand use Teams' toggle shortcuts. Screen sharing opens the sharing controls: selecting content or stopping an existing share can require additional interaction, so it is not a reliable one-button on/off toggle. The chat reaction action opens the reaction UI for the last message; it does not send a specific reaction or a meeting reaction.

Declining an incoming call and ending an active call are separate actions. This avoids sending both shortcuts for one button press. The zoom adjustment counts shortcut steps sent by the plugin; it is not a reading of Teams' actual zoom state.

The Teams speaker toggle uses the documented `Ctrl+Shift+U` shortcut. The shared-content zoom adjustment uses `Alt+Shift++`, `Alt+Shift+-`, and `Alt+Shift+0`; it does not change Teams' overall interface zoom.

Other documented shortcuts expose Teams search (`Ctrl+E`), Go to chat/channel (`Ctrl+G`), and reactions for the last message (`Ctrl+Alt+R`). These open the relevant Teams UI; they do not choose a destination or a specific emoji. The lobby action sends `Ctrl+Shift+Y` and only works in the relevant meeting notification context; verify its effect in the current client before assigning it to a prominent button.

Shortcuts can vary with the Teams shortcut layout and keyboard layout. See Microsoft's [current keyboard shortcut reference](https://support.microsoft.com/en-us/accessibility/teams/keyboard-shortcuts) and test the actions with the installed client.

For Teams-internal meeting apps, cloud meeting metadata, or calling bots, use the corresponding supported Teams/Graph APIs as separate integrations. They do not provide a generic API for an unrelated desktop plugin to control the local Teams meeting UI.

Microsoft also describes a [third-party device API](https://support.microsoft.com/en-gb/teams/calls-devices/connect-to-third-party-devices-in-microsoft-teams) with controls for microphone, camera, hand and reactions, subject to client and administrator settings. The public user documentation does not specify a developer protocol or SDK. [Elgato reports](https://help.elgato.com/hc/en-us/articles/26249796361613-How-to-pair-Stream-Deck-plugin-with-Microsoft-Teams) that its earlier integration was discontinued, so current availability and developer access need confirmation with Microsoft before relying on it. This plugin does not use that API.

## Manual build and release

The **Build, test and release** GitHub Actions workflow runs only via `workflow_dispatch`. It tests shortcut dispatch using a fake SDK, extracts the SDK files from the Loupedeck installer on a GitHub-hosted Windows runner (without installing it), builds against Plugin API 6.5.0 (so the artifact requires Logi Plugin Service 6.5.0 or newer), and packs and verifies an `.lplug4` artifact. The installer must have a valid Authenticode signature and match the pinned SHA-256 from the [Windows Package Manager manifest for Loupedeck 6.5.0.429](https://github.com/microsoft/winget-pkgs/tree/master/manifests/l/Loupedeck/Loupedeck/6.5.0.429). If the hash no longer matches, the build fails until a trusted new installer and hash are reviewed and pinned.

The workflow sets the package minimum to the extracted Plugin API's file version. Host-provided SDK assemblies are not packaged; the host's own YamlDotNet (16.3.0 in 6.5.0) remains affected by the advisory below. If `YamlDotNet.dll` is nevertheless included in the output, it checks that it matches the host DLL and that the host's dependency manifest identifies a stable package version of at least 18.1.2, addressing [GHSA-r5w3-c3gf-w53h](https://github.com/advisories/GHSA-r5w3-c3gf-w53h). If Logitech has not supplied a compatible fixed SDK, packaging stops; do not independently replace the host's DLL. This check does not assess other host-installed components. A successful automated run does not verify Teams, an actual device, installation, or state synchronization.

To publish a release, run the workflow on the desired commit with `publish` enabled and a tag such as `0.2`. After a successful build, the release job creates the tag on that commit, or reuses it if it already points there; it will not move an existing tag. Tags must have two or three numeric components, optionally prefixed with `v`; for example, `0.2` and `v0.2` both produce package version `0.2.0`. The workflow updates the package metadata in the build output, not the source file. The build job has read-only repository access; the separate release job requires permission to create tags and releases. Without `publish`, no tag is created, the source version is used and only a build artifact is uploaded. Local shortcut tests run with `dotnet run --project tests/ShortcutTests/ShortcutTests.csproj`.

## FOSS and SBOM

See [FOSS.md](./FOSS.md) for the project's license and known third-party/runtime components. Build Release first, then generate `sbom.json` from both the .NET dependency graph and the actual copy-local assemblies:

```powershell
.\scripts\Generate-Sbom.ps1
```

The script uses the installed CycloneDX .NET tool and the local Logi Plugin Service dependency manifest. The checked-in BOM predates the plugin identity change and must be regenerated on Windows after a Release build; it does not describe the new build.

## Development notes

The [Loupedeck + Teams skill](./.github/skills/loupedeck-teams-integration/SKILL.md) captures the integration boundaries, SDK references, and validation requirements.

### Icons

The action icons are static, state-neutral PNGs embedded in the plugin. Their editable vector source is [`Icons/ActionIcons.svg`](./Icons/ActionIcons.svg); updating the SVG requires re-exporting the corresponding `Actions/Action*.png` files.

#### Colors (RGB)

<ul>
<li>green: 0,111,12</li>
<li>red: 255,25,0</li>
<li>grey: 150,150,150</li>
<li>blue: 54,176,239</li>
<li>orange: 255,160,0</li>
<li>yellow: 255,224,0</li>
</ul>
