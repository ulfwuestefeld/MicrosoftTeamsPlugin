namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class DenyCall : TeamsShortcutCommand
    {
        public DenyCall()
            : base("Decline call", "Decline an incoming Teams call", VirtualKeyCode.KeyD,
                ModifierKey.Control | ModifierKey.Shift, "ActionDenyCall.png")
        {
        }
    }
}
