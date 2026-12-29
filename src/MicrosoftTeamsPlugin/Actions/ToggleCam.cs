namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class ToggleCam : TeamsShortcutCommand
    {
        public ToggleCam()
            : base("Toggle camera", "Toggle the camera in a Teams meeting", VirtualKeyCode.KeyO,
                ModifierKey.Control | ModifierKey.Shift, "ActionToggleCam.png")
        {
        }
    }
}
