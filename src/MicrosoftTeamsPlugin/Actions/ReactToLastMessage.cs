namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class ReactToLastMessage : TeamsShortcutCommand
    {
        public ReactToLastMessage()
            : base("React to last message", "Open reactions for the last message in Teams",
                VirtualKeyCode.KeyR, ModifierKey.Control | ModifierKey.Alt, "ActionReactToLastMessage.png")
        {
        }
    }
}
