namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class AcceptCall : TeamsShortcutCommand
    {
        public AcceptCall()
            : base("Accept audio call", "Accept an incoming Teams audio call", VirtualKeyCode.KeyS,
                ModifierKey.Control | ModifierKey.Shift, "ActionAcceptCall.png")
        {
        }
    }
}
