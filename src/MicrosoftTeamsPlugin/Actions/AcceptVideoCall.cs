namespace Loupedeck.MicrosoftTeamsPlugin.Actions
{
    public class AcceptVideoCall : TeamsShortcutCommand
    {
        public AcceptVideoCall()
            : base("Accept video call", "Accept an incoming Teams video call", VirtualKeyCode.KeyA,
                ModifierKey.Control | ModifierKey.Shift, "AcceptVideoCall0.png")
        {
        }
    }
}
