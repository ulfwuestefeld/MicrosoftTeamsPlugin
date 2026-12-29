namespace Loupedeck.UlfwuestefeldTeamsPlugin
{
    using System;

    internal static class PluginLog
    {
        private static PluginLogFile _pluginLogFile;

        public static void Init(PluginLogFile pluginLogFile)
        {
            pluginLogFile.CheckNullArgument(nameof(pluginLogFile));
            PluginLog._pluginLogFile = pluginLogFile;
        }

        public static void Info(String text) => PluginLog._pluginLogFile?.Info(text);

        public static void Error(Exception exception, String text) =>
            PluginLog._pluginLogFile?.Error(exception, text);
    }
}
