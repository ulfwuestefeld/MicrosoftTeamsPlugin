namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class AcceptVideoCall : TeamsShortcutCommand
    {
        public AcceptVideoCall()
            : base("Accept video call", "Accept an incoming Teams video call", VirtualKeyCode.KeyA,
                ModifierKey.Control | ModifierKey.Shift, "ActionAcceptVideoCall.png")
        {
        }
    }
}
