namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    using System;
    using Loupedeck.UlfwuestefeldTeamsPlugin;

    public class AdjustZoom : PluginDynamicAdjustment
    {
        private Int64 _counter;
        private readonly String _imageResource;

        public AdjustZoom()
            : base(displayName: "Shared content zoom", description: "Zoom shared content in or out; press to reset",
                groupName: "Microsoft Teams", hasReset: true)
        {
            this._imageResource = "ActionAdjustZoom.png";
        }

        protected override void ApplyAdjustment(String actionParameter, Int32 diff)
        {
            var steps = Math.Abs((Int64)diff);
            var direction = diff < 0 ? -1L : 1L;
            try
            {
                for (var i = 0L; i < steps; i++)
                {
                    var key = diff < 0 ? VirtualKeyCode.Minus : VirtualKeyCode.Add;
                    this.Plugin.ClientApplication.SendKeyboardShortcut(
                        key, ModifierKey.Alt | ModifierKey.Shift);
                    this._counter += direction;
                }
            }
            finally
            {
                this.AdjustmentValueChanged();
            }
        }

        protected override BitmapImage GetCommandImage(String actionParameter, PluginImageSize imageSize) =>
            PluginResources.ReadImage(this._imageResource);

        protected override void RunCommand(String actionParameter)
        {
            this._counter = 0;
            this.Plugin.ClientApplication.SendKeyboardShortcut(
                VirtualKeyCode.Key0, ModifierKey.Alt | ModifierKey.Shift);
            this.AdjustmentValueChanged();
        }

        protected override String GetAdjustmentValue(String actionParameter) => this._counter.ToString();
    }
}
