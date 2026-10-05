namespace Loupedeck.MicrosoftTeamsPlugin.Actions
{
    public class ToggleCam : TeamsShortcutCommand
    {
        public ToggleCam()
            : base("Toggle camera", "Toggle the camera in a Teams meeting", VirtualKeyCode.KeyO,
                ModifierKey.Control | ModifierKey.Shift, "ToggleCam0.png")
        {
        }
    }
}
