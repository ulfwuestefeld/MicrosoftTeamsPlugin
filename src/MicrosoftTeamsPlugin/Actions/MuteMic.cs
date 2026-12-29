namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class MuteMic : TeamsShortcutCommand
    {
        public MuteMic()
            : base("Mute microphone", "Toggle microphone mute in Teams", VirtualKeyCode.KeyM,
                ModifierKey.Control | ModifierKey.Shift, "ActionMuteMic.png")
        {
        }
    }
}
