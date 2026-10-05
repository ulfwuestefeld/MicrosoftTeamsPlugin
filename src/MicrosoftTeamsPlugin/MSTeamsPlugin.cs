namespace Loupedeck.MicrosoftTeamsPlugin
{
    using System;

    public class MSTeamsPlugin : Plugin
    {
        public override Boolean UsesApplicationApiOnly => false;

        public override Boolean HasNoApplication => false;

        public MSTeamsPlugin()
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
