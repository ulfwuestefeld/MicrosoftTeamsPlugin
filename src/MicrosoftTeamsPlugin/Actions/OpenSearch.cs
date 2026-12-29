namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class OpenSearch : TeamsShortcutCommand
    {
        public OpenSearch()
            : base("Open Teams search", "Open the Teams search box",
                VirtualKeyCode.KeyE, ModifierKey.Control, "ActionOpenSearch.png")
        {
        }
    }
}
