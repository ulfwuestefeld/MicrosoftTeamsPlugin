namespace Loupedeck.MicrosoftTeamsPlugin.Actions
{
    public class Screenshare : TeamsShortcutCommand
    {
        public Screenshare()
            : base("Share screen", "Start or stop screen sharing in Teams", VirtualKeyCode.KeyE,
                ModifierKey.Control | ModifierKey.Shift, "Screenshare0.png")
        {
        }
    }
}
