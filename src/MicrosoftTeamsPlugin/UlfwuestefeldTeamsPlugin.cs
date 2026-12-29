namespace Loupedeck.UlfwuestefeldTeamsPlugin
{
    using System;

    public class UlfwuestefeldTeamsPlugin : Plugin
    {
        public override Boolean UsesApplicationApiOnly => false;

        public override Boolean HasNoApplication => false;

        public UlfwuestefeldTeamsPlugin()
        {
            PluginLog.Init(this.Log);
            PluginResources.Init(this.Assembly);
        }

        public override void Load()
        {
            PluginLog.Info("Microsoft Teams plugin loaded.");
        }

        public override void Unload()
        {
            PluginLog.Info("Microsoft Teams plugin unloaded.");
        }
    }
}
