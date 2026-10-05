namespace Loupedeck.MicrosoftTeamsPlugin.Actions
{
    public class RaiseHand : TeamsShortcutCommand
    {
        public RaiseHand()
            : base("Raise hand", "Raise or lower your hand in a Teams meeting", VirtualKeyCode.KeyK,
                ModifierKey.Control | ModifierKey.Shift, "RaiseHand0.png")
        {
        }
    }
}
