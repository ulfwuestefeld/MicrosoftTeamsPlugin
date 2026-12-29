namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class HangupCall : TeamsShortcutCommand
    {
        public HangupCall()
            : base("End call", "Leave or end the current Teams call", VirtualKeyCode.KeyH,
                ModifierKey.Control | ModifierKey.Shift, "ActionHangupCall.png")
        {
        }
    }
}
