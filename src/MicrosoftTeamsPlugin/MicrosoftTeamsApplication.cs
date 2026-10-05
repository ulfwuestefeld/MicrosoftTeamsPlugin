namespace Loupedeck.MicrosoftTeamsPlugin
{
    using System;

    public class MicrosoftTeamsApplication : ClientApplication
    {
        protected override String GetProcessName() => "ms-teams";

        protected override String GetBundleName() => "";

        public override ClientApplicationStatus GetApplicationStatus() => ClientApplicationStatus.Unknown;
    }
}
