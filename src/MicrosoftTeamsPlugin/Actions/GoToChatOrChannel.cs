namespace Loupedeck.MicrosoftTeamsPlugin.Actions
{
    public class GoToChatOrChannel : TeamsShortcutCommand
    {
        public GoToChatOrChannel()
            : base("Go to chat or channel", "Open Teams Go to to find a chat or channel",
                VirtualKeyCode.KeyG, ModifierKey.Control, "GoToChatOrChannel.png")
        {
        }
    }
}
