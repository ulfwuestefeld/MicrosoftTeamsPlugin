using Loupedeck;
using Loupedeck.UlfwuestefeldTeamsPlugin;
using Loupedeck.UlfwuestefeldTeamsPlugin.Actions;

var application = new UlfwuestefeldTeamsApplication();
if (application.ProcessName != "ms-teams") throw new Exception("Incorrect Teams process name");
var actualPlugin = new UlfwuestefeldTeamsPlugin();
if (actualPlugin.HasNoApplication || actualPlugin.UsesApplicationApiOnly)
    throw new Exception("The plugin must be linked to the client for keyboard shortcuts");

var ctrlShift = ModifierKey.Control | ModifierKey.Shift;
var cases = new (PluginDynamicCommand Command, VirtualKeyCode Key, ModifierKey Modifiers)[]
{
    (new ToggleCam(), VirtualKeyCode.KeyO, ctrlShift),
    (new RaiseHand(), VirtualKeyCode.KeyK, ctrlShift),
    (new MuteMic(), VirtualKeyCode.KeyM, ctrlShift),
    (new Screenshare(), VirtualKeyCode.KeyE, ctrlShift),
    (new ReactToLastMessage(), VirtualKeyCode.KeyR, ModifierKey.Control | ModifierKey.Alt),
    (new DenyCall(), VirtualKeyCode.KeyD, ctrlShift),
    (new HangupCall(), VirtualKeyCode.KeyH, ctrlShift),
    (new AcceptCall(), VirtualKeyCode.KeyS, ctrlShift),
    (new AcceptVideoCall(), VirtualKeyCode.KeyA, ctrlShift),
    (new AdmitFromLobby(), VirtualKeyCode.KeyY, ctrlShift),
    (new GoToChatOrChannel(), VirtualKeyCode.KeyG, ModifierKey.Control),
    (new OpenSearch(), VirtualKeyCode.KeyE, ModifierKey.Control),
    (new ToggleSpeaker(), VirtualKeyCode.KeyU, ctrlShift),
};

new AdjustZoom().Image();

foreach (var (command, key, modifiers) in cases)
{
    var plugin = new Plugin();
    command.Plugin = plugin;
    command.Image();
    command.Execute();
    command.Execute();
    if (plugin.ClientApplication.Sent.Count != 2 ||
        plugin.ClientApplication.Sent.Any(sent => sent != (key, modifiers)))
        throw new Exception($"Incorrect dispatch for {command.GetType().Name}");

    plugin.ClientApplication.Fail = true;
    try
    {
        command.Execute();
        throw new Exception($"Dispatch failure was hidden by {command.GetType().Name}");
    }
    catch (InvalidOperationException) { }
}

Console.WriteLine($"Passed {cases.Length} shortcut dispatch checks.");
