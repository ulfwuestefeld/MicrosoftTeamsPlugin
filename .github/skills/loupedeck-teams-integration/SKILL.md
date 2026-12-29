---
name: loupedeck-teams-integration
description: Develop, debug, and restore this repository's Loupedeck/Logi Actions SDK plugin for Microsoft Teams. Use when changing C# plugin actions, upgrading or troubleshooting the Actions SDK integration, checking Teams desktop controls, or deciding whether a TeamsJS, Microsoft Graph, or calling/bot API is appropriate.
---

# Loupedeck and Microsoft Teams integration

Use this skill to make the existing Loupedeck plugin work with the currently supported Logi Plugin Service and Microsoft Teams client. Treat the repository as a legacy implementation to validate, not as proof that old shortcuts, process names, or SDK calls still work.

## Source-of-truth policy

- For Actions SDK behavior, start at the [Logi Actions SDK docs](https://logitech.github.io/actions-sdk-docs/) and use the current [AI documentation setup](https://logitech.github.io/actions-sdk-docs/ai-friendly-documentation-setup/). The docs publish `llms.txt`, `llms-full.txt`, and a `.md` twin for each page. Fetch the relevant pages for the installed SDK/host version instead of relying on memory.
- Read the [Logitech Actions SDK repository](https://github.com/Logitech/actions-sdk), especially `DemoPlugin`, for current C# project structure and examples. It is example code, not a substitute for version-specific API documentation.
- On Windows, use the installed `C:\Program Files\Logi\LogiPluginService\PluginApi.xml` for member-level API information where available. It reflects the local Plugin Service API version; pair it with the online docs for lifecycle and project-structure guidance.
- For Teams behavior, prefer current [Microsoft Teams platform documentation](https://learn.microsoft.com/en-us/microsoftteams/platform/), the [Teams meeting apps overview](https://learn.microsoft.com/en-us/microsoftteams/platform/apps-in-teams-meetings/teams-apps-in-meetings), the [TeamsJS meeting module reference](https://learn.microsoft.com/en-us/javascript/api/@microsoft/teams-js/meeting?view=msteams-client-js-latest), and [Microsoft Graph documentation](https://learn.microsoft.com/en-us/graph/).
- Re-check pages and client behavior before implementing. Teams, the SDK, shortcuts, process identity, permissions, and package formats evolve independently.

## Understand which Teams surface is being integrated

Choose the supported interface for the user's actual goal; these APIs are not interchangeable:

1. **Control the locally running Teams desktop client** (for example, mute or camera toggle): this is desktop input automation. Prefer a documented, currently verified Teams keyboard shortcut sent through the SDK's application integration, if that meets the requirement. Verify focus, client version, shortcut availability, and the current meeting UI. Do not describe a shortcut action as a Teams API.
2. **Build an app that runs inside Teams or a meeting**: use the Teams app platform and TeamsJS APIs supported in that host context. Meeting-scoped behavior requires an actual meeting app, its manifest/capabilities, the Teams client runtime, and applicable tenant/user policies. These APIs do not give an unrelated Loupedeck process a general-purpose remote-control channel to the desktop client.
3. **Read or manage supported cloud resources** (such as meeting metadata, chats, or recordings): use the relevant Microsoft Graph API with the correct delegated or application permissions and consent. `onlineMeeting` is a meeting-resource API; its create/read/update/delete and recording/transcript operations are not a generic API for pressing the local Teams meeting controls.
4. **Build a calling bot or real-time media integration**: use the supported Teams/Graph communications and bot/calling platform, with its distinct identity, permissions, hosting, and media requirements. This is a different product architecture from sending a local keyboard shortcut.

Never infer that an API exists because a similarly named Graph resource or TeamsJS method exists. Confirm the API's scope, host requirements, operation, permission model, and support status in current official documentation before selecting it.

Microsoft's [third-party device documentation](https://support.microsoft.com/en-gb/teams/calls-devices/connect-to-third-party-devices-in-microsoft-teams) describes pairing for local meeting controls, including microphone, camera, hand and reactions. Its public user guide does not establish a developer protocol or SDK, and [Elgato reports discontinuation of its earlier integration](https://help.elgato.com/hc/en-us/articles/26249796361613-How-to-pair-Stream-Deck-plugin-with-Microsoft-Teams). Confirm current availability and developer access with Microsoft before selecting it; do not assume TeamsJS or Graph provides the same local control.

## Inspect before editing

1. Check the working tree and preserve pre-existing changes. Identify the exact requested behavior and whether it must work in a call, meeting, chat, or outside Teams.
2. Inspect the plugin project, solution, package manifest, build/post-build steps, action registration, images, and local SDK references. Determine the installed Logitech host (Loupedeck or Options+), Plugin Service/API version, target OS, Teams client version/channel, and architecture.
3. For Windows application activation, inspect the actual running Teams executable/process name on the target machine. Do not assume the legacy `"Teams"` process name identifies the current client. If multiple supported names are necessary, use the SDK's documented multi-process mechanism and test each one.
4. Check the installed Plugin API XML and the matching SDK docs before using or replacing SDK members. The current C# guide describes a .NET 8 / Logi Plugin Tool workflow; this does **not** establish that an older Plugin API 2.0 project can be retargeted mechanically. Resolve host/API/runtime compatibility first.
5. Trace each affected action from discovery and package registration through invocation, application focus, input dispatch, image/value refresh, and user-visible result. Keep unrelated legacy behavior intact.

## Actions SDK implementation rules

- Use the C# SDK's documented action types: `PluginDynamicCommand` for discrete presses and `PluginDynamicAdjustment` for encoder changes. Follow the matching SDK version's constructor signatures, lifecycle, parameter, image, and notification patterns.
- A command's local state is not the Teams state. A boolean toggled after sending a shortcut is only an optimistic local indicator; it can drift if the shortcut is ignored, Teams is unfocused, a user changes the setting elsewhere, a meeting ends, or the client changes state. Do not present it as synchronized truth unless a supported state source is actually implemented and tested.
- Prefer truthful feedback: static action icon for unobservable operations, or an explicit status model whose update source and failure behavior are documented. Notify the Plugin Service when the action value/image really changes, using the SDK's current notification API.
- Keep commands safe and intentional. A single button must not accidentally perform two distinct operations (for example, reject an incoming call and hang up an active call) unless that behavior is explicit, context-aware, and verified.
- Application linking and shortcut activation are separate concerns. Verify `ClientApplication` process matching, application status, plugin `HasNoApplication` / `UsesApplicationApiOnly` values, and package capabilities such as application association or activation against current docs. Configure only the capabilities required by the chosen design.
- Use the SDK logging mechanism for diagnostic failures. Log useful context without logging access tokens, meeting content, personal data, or other secrets. Do not hide failures behind success-like UI state.
- Preserve the existing project conventions and package layout unless a tested SDK migration requires a deliberate change. Do not blindly copy the latest demo project over the legacy project.

## Repository-specific baseline

At skill creation, this repository has a legacy C# project under `src/MicrosoftTeamsPlugin`, targets .NET Framework 4.7.2, references `PluginApi` 2.0.0.0 from the installed Loupedeck path, and uses an old-style `.csproj` with explicit `Compile` entries and post-build scripts. It has `MicrosoftTeams.lp5` at the root and `metadata/LoupedeckPackage.yaml` in the project. Re-check these facts before every migration; they can change.

The current migrated development build targets `net10.0` against Logi Plugin Service 6.4.2.3414. Its package identity is `UlfwuestefeldTeams`; keep this distinct from Logitech's `MicrosoftTeams` ID and the earlier `MSTeams` build. The validation host originally had Logitech's version 6.0.3.2983 installed alongside the separate `MicrosoftTeams.dat` settings file; never remove or repurpose that file during local testing. The current build emits `plugin4` / `.lplug4`; the root `.lp5` is a `Profile5` profile and is not consumed by this build.

Existing action classes under `src/MicrosoftTeamsPlugin/Actions` call `ClientApplication.SendKeyboardShortcut`. Their historical mappings are clues only, **not verified current Teams behavior**:

| Legacy action | Historical input in source | Required revalidation |
|---|---|---|
| Mute/unmute | Ctrl+Shift+M | Current Teams shortcut, focus, toggle result and state feedback |
| Camera toggle | Ctrl+Shift+O | Current Teams shortcut, meeting availability and focus |
| Screen share | Ctrl+Shift+E | Current Teams shortcut and screen/share picker behavior |
| Raise hand | Ctrl+Shift+K | Current Teams shortcut and hand-state feedback |
| Accept call | Ctrl+Shift+S | Current Teams incoming-call behavior |
| Accept video call | Ctrl+Shift+A | Current Teams incoming-call behavior |
| Deny/hang up | Ctrl+Shift+D followed by Ctrl+Shift+H | Separate reject vs. hang-up semantics; prevent unintended second command |
| Shared-content zoom | Alt+Shift+plus/minus/0 | Teams documents these for zooming and panning shared content |
| React to last message | Ctrl+Alt+R | Opens reactions for the last message; does not select an emoji |
| Open search | Ctrl+E | Opens Teams search |
| Go to chat or channel | Ctrl+G | Opens Go to; user still selects the destination |
| Admit from lobby | Ctrl+Shift+Y | Requires the relevant meeting lobby notification; verify exact effect in client |

The current shortcut actions use static icons instead of optimistic state, and the application class uses `"ms-teams"` and `Unknown` status. Verify these assumptions against the installed/current client. If an SDK action change is made, also inspect the project compile/resource entries, embedded images, `.yaml` and `.lp5` package metadata, and build scripts; a source file that is not included/packaged is not a functioning action.

## Teams integration quality and security

- For Graph, identify the exact endpoint and API version, use least-privilege permissions, distinguish delegated from application access, account for admin consent and tenant policies, and follow pagination, throttling (`Retry-After`), token expiry, and documented error handling. Use the supported Microsoft identity platform/MSAL flow appropriate to the app; never embed client secrets in a desktop plugin.
- Handle Teams app manifests and meeting capabilities as deployment/configuration requirements, not as code-only switches. Verify app installation, meeting context, user role, admin policy, and supported clients when a feature depends on them.
- Avoid scraping Teams' DOM, automating private Electron internals, inspecting local databases, calling undocumented endpoints, or relying on private IPC/protocols. These are fragile and may expose user data. Do not use application UI automation as a substitute for a supported cloud/API contract.
- Do not request broad Graph permissions for a local shortcut-only plugin. Do not store meeting content, auth tokens, or personal information unless the feature requires it and the storage/security design is explicit.

## Validation workflow

1. Build with the repository's existing solution/project and supported toolchain first; report baseline/environment blockers accurately. Do not silently modernize target framework or package format merely to make a local build pass.
2. Install/run the plugin through the relevant Logitech host and confirm it loads, actions are discoverable, and the plugin logs show no load or dispatch failures.
3. Test each changed action against the current Teams client: Teams foreground and not foreground, meeting active and inactive, relevant call/meeting UI present and absent, shortcut dispatch, resulting UI state, repeated presses, and app switches. Test the actual required host/device combination.
4. Test state claims independently: change Teams state outside the plugin and confirm any displayed state remains truthful. If synchronization is unavailable, remove the misleading toggle indication rather than claiming success.
5. Test packaging and installation using the supported SDK workflow, and verify the generated plugin artifact contains the assembly, metadata, resources, and required runtime files.
6. Summarize verified behavior, unsupported cases, host/client/API versions tested, and remaining limitations. Distinguish build success from runtime integration success.

## Primary references

- [Actions SDK AI-friendly docs setup](https://logitech.github.io/actions-sdk-docs/ai-friendly-documentation-setup/)
- [Actions SDK C# introduction](https://logitech.github.io/actions-sdk-docs/csharp/plugin-development/introduction.md)
- [Actions SDK: simple command](https://logitech.github.io/actions-sdk-docs/csharp/tutorial/add-a-simple-command.md)
- [Actions SDK: simple adjustment](https://logitech.github.io/actions-sdk-docs/csharp/tutorial/add-a-simple-adjustment.md)
- [Actions SDK: link a plugin to an application](https://logitech.github.io/actions-sdk-docs/csharp/tutorial/link-the-plugin-to-an-application.md)
- [Actions SDK: plugin capabilities](https://logitech.github.io/actions-sdk-docs/csharp/plugin-features/plugin-capabilities.md)
- [Actions SDK: logging](https://logitech.github.io/actions-sdk-docs/csharp/plugin-features/logging.md)
- [Logitech Actions SDK samples](https://github.com/Logitech/actions-sdk)
- [Teams meeting apps](https://learn.microsoft.com/en-us/microsoftteams/platform/apps-in-teams-meetings/teams-apps-in-meetings)
- [TeamsJS meeting module](https://learn.microsoft.com/en-us/javascript/api/@microsoft/teams-js/meeting?view=msteams-client-js-latest)
- [Microsoft Graph `onlineMeeting`](https://learn.microsoft.com/en-us/graph/api/resources/onlinemeeting?view=graph-rest-1.0)
- [Teams Developer Portal](https://dev.teams.microsoft.com/)
