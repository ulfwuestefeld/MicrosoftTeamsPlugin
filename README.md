# MicrosoftTeamsPlugin
Loupedeck / Logi Actions plugin for the Microsoft Teams desktop client.

- - -

## Build and install for development

This is a Windows application plugin built against the installed Logi Plugin Service API.

Prerequisites:

- .NET 10 SDK (the installed PluginApi 6.4.2 assembly references `System.Runtime` 10)
- Logitech Options+ or Loupedeck with Logi Plugin Service 6.0 or newer
- Microsoft Teams desktop client

Build the solution:

```powershell
dotnet build .\src\MicrosoftTeamsPlugin.sln
```

The project references `PluginApi.dll` from `C:\Program Files\Logi\LogiPluginService\`. A successful build creates a development plugin link in the Logi Plugin Service plug-in directory and asks the service to reload the plugin. The development build uses the separate plugin ID `MSTeams`, so it can be tested alongside Logitech's `MicrosoftTeams` plugin without replacing it. If the plugin does not appear, restart Logi Plugin Service and inspect its plugin logs.

Create and validate a distributable package:

```powershell
logiplugintool pack .\bin\Release\ .\MSTeams_1.0.0.lplug4
logiplugintool verify .\MSTeams_1.0.0.lplug4
```

Build Release before packaging. The plugin package targets Windows and devices in the Loupedeck CT family.
The root `MicrosoftTeams.lp5` is a Loupedeck `Profile5` profile, not a plugin binary. The current `plugin4` build and `.lplug4` packaging flow do not use it, but retain it if you want to preserve or import that saved profile.

## Actions and limitations

The plugin dispatches Teams keyboard shortcuts through the supported Actions SDK application integration. The shortcuts are client-defined; review Teams' current shortcut list and test with the current client before relying on them. The local button icons are static: the plugin has no supported Teams client-state API, so it does not claim to know whether the microphone, camera, hand, or sharing state actually changed.

Declining an incoming call and ending an active call are separate actions. This avoids sending both shortcuts for one button press. The zoom adjustment counts shortcut steps sent by the plugin; it is not a reading of Teams' actual zoom state.

The Teams speaker toggle uses the documented `Ctrl+Shift+U` shortcut. The shared-content zoom adjustment uses `Alt+Shift++`, `Alt+Shift+-`, and `Alt+Shift+0`; it does not change Teams' overall interface zoom.

Other documented shortcuts expose Teams search (`Ctrl+E`), Go to chat/channel (`Ctrl+G`), and reactions for the last message (`Ctrl+Alt+R`). These open the relevant Teams UI; they do not choose a destination or a specific emoji. The lobby action sends `Ctrl+Shift+Y` and only works in the relevant meeting notification context; verify its effect in the current client before assigning it to a prominent button.

Shortcuts can vary with the Teams shortcut layout and keyboard layout. See Microsoft's [current keyboard shortcut reference](https://support.microsoft.com/en-us/accessibility/teams/keyboard-shortcuts) and test the actions with the installed client.

For Teams-internal meeting apps, cloud meeting metadata, or calling bots, use the corresponding supported Teams/Graph APIs as separate integrations. They do not provide a generic API for an unrelated desktop plugin to control the local Teams meeting UI.

## FOSS and SBOM

See [FOSS.md](./FOSS.md) for the project's license and known third-party/runtime components. Build Release first, then generate `sbom.json` from both the .NET dependency graph and the actual copy-local assemblies:

```powershell
.\scripts\Generate-Sbom.ps1
```

The script uses the installed CycloneDX .NET tool and the local Logi Plugin Service dependency manifest. Rebuild and regenerate the BOM after changing the SDK, target framework, or assembly references.

## Development notes

The [Loupedeck + Teams skill](./.github/skills/loupedeck-teams-integration/SKILL.md) captures the integration boundaries, SDK references, and validation requirements.

### Icons

#### Colors (RGB)

<ul>
<li>green: 0,111,12</li>
<li>red: 255,25,0</li>
<li>grey: 150,150,150</li>
<li>blue: 54,176,239</li>
<li>orange: 255,160,0</li>
<li>yellow: 255,224,0</li>
</ul>
