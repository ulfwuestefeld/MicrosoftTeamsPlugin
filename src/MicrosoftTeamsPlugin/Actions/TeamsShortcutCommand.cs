namespace Loupedeck.UlfwuestefeldTeamsPlugin.Actions
{
    using System;
    using Loupedeck.UlfwuestefeldTeamsPlugin;

    public abstract class TeamsShortcutCommand : PluginDynamicCommand
    {
        private readonly String _displayName;
        private readonly VirtualKeyCode _key;
        private readonly ModifierKey _modifiers;
        private readonly String _imageResource;

        protected TeamsShortcutCommand(
            String displayName,
            String description,
            VirtualKeyCode key,
            ModifierKey modifiers,
            String imageResource)
            : base(displayName, description, "Microsoft Teams")
        {
            this._displayName = displayName;
            this._key = key;
            this._modifiers = modifiers;
            this._imageResource = imageResource;
        }

        protected override BitmapImage GetCommandImage(String actionParameter, PluginImageSize imageSize) =>
            PluginResources.ReadImage(this._imageResource);

        protected override void RunCommand(String actionParameter)
        {
            try
            {
                this.Plugin.ClientApplication.SendKeyboardShortcut(this._key, this._modifiers);
            }
            catch (Exception exception)
            {
                PluginLog.Error(exception, $"Failed to send the Teams shortcut for '{this._displayName}'.");
                throw;
            }
        }
    }
}
