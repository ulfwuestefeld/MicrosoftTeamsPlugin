namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class ToggleSpeaker : TeamsShortcutCommand
    {
        public ToggleSpeaker()
            : base("Toggle speaker", "Toggle speaker audio in a Teams call", VirtualKeyCode.KeyU,
                ModifierKey.Control | ModifierKey.Shift, "ActionToggleSpeaker.png")
        {
        }
    }
}
