namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class RaiseHand : TeamsShortcutCommand
    {
        public RaiseHand()
            : base("Raise or lower hand", "Raise or lower your hand in a Teams meeting", VirtualKeyCode.KeyK,
                ModifierKey.Control | ModifierKey.Shift, "ActionRaiseHand.png")
        {
        }
    }
}
