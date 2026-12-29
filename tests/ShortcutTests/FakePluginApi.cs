using System.Reflection;

namespace Loupedeck
{
    [Flags]
    public enum ModifierKey { Control = 1, Shift = 2, Alt = 4 }
    public enum VirtualKeyCode { KeyA, KeyD, KeyE, KeyG, KeyH, KeyK, KeyM, KeyO, KeyR, KeyS, KeyU, KeyY, Key0, Add, Minus }
    public enum PluginImageSize { Small }
    public class BitmapImage { }
    public class PluginLogFile
    {
        public void Info(string text) { }
        public void Error(Exception exception, string text) { }
    }

    public static class Extensions
    {
        public static void CheckNullArgument(this object value, string name) => ArgumentNullException.ThrowIfNull(value, name);
        public static string FindFileOrThrow(this Assembly assembly, string name) =>
            assembly.GetManifestResourceNames().Single(resource => resource.EndsWith("." + name, StringComparison.Ordinal));
        public static BitmapImage ReadImage(this Assembly assembly, string name) => new();
    }

    public enum ClientApplicationStatus { Unknown }
    public class ClientApplication
    {
        public List<(VirtualKeyCode Key, ModifierKey Modifiers)> Sent { get; } = new();
        public bool Fail { get; set; }
        protected virtual string GetProcessName() => "";
        protected virtual string GetBundleName() => "";
        public virtual ClientApplicationStatus GetApplicationStatus() => ClientApplicationStatus.Unknown;
        public string ProcessName => GetProcessName();
        public void SendKeyboardShortcut(VirtualKeyCode key, ModifierKey modifiers)
        {
            if (Fail) throw new InvalidOperationException("Dispatch failed");
            Sent.Add((key, modifiers));
        }
    }

    public class Plugin
    {
        public ClientApplication ClientApplication { get; } = new();
        public PluginLogFile Log { get; } = new();
        public Assembly Assembly => GetType().Assembly;
        public virtual bool UsesApplicationApiOnly => false;
        public virtual bool HasNoApplication => false;
        public virtual void Load() { }
        public virtual void Unload() { }
    }

    public abstract class PluginDynamicCommand
    {
        protected PluginDynamicCommand(string displayName, string description, string groupName) { }
        public Plugin Plugin { get; set; }
        protected abstract BitmapImage GetCommandImage(string actionParameter, PluginImageSize imageSize);
        protected abstract void RunCommand(string actionParameter);
        public void Execute() => RunCommand(null);
        public BitmapImage Image() => GetCommandImage(null, PluginImageSize.Small);
    }

    public abstract class PluginDynamicAdjustment
    {
        protected PluginDynamicAdjustment(string displayName, string description, string groupName, bool hasReset) { }
        public Plugin Plugin { get; set; }
        protected abstract void ApplyAdjustment(string actionParameter, int diff);
        protected abstract BitmapImage GetCommandImage(string actionParameter, PluginImageSize imageSize);
        protected abstract void RunCommand(string actionParameter);
        protected abstract string GetAdjustmentValue(string actionParameter);
        protected void AdjustmentValueChanged() { }
        public BitmapImage Image() => GetCommandImage(null, PluginImageSize.Small);
    }
}
