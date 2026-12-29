namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    public class AdmitFromLobby : TeamsShortcutCommand
    {
        public AdmitFromLobby()
            : base("Admit from lobby", "Admit people from a Teams meeting lobby notification",
                VirtualKeyCode.KeyY, ModifierKey.Control | ModifierKey.Shift, "ActionAdmitFromLobby.png")
        {
        }
    }
}
