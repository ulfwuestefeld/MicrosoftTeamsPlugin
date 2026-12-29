namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class Screenshare : TeamsShortcutCommand
    {
        public Screenshare()
            : base("Share screen", "Open the Teams screen sharing controls", VirtualKeyCode.KeyE,
                ModifierKey.Control | ModifierKey.Shift, "ActionScreenshare.png")
        {
        }
    }
}
