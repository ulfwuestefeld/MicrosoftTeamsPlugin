namespace Loupedeck.UlfwuestefeldTeamsPlugin
{
    using System;

    public class UlfwuestefeldTeamsApplication : ClientApplication
    {
        protected override String GetProcessName() => "ms-teams";

        protected override String GetBundleName() => "";

        public override ClientApplicationStatus GetApplicationStatus() => ClientApplicationStatus.Unknown;
    }
}
