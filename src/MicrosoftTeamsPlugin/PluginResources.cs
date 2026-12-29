namespace Loupedeck.UlfwuestefeldTeamsPlugin
{
    using System;
    using System.Reflection;

    internal static class PluginResources
    {
        private static Assembly _assembly;

        public static void Init(Assembly assembly)
        {
            assembly.CheckNullArgument(nameof(assembly));
            PluginResources._assembly = assembly;
        }

        public static BitmapImage ReadImage(String resourceName) =>
            PluginResources._assembly.ReadImage(PluginResources._assembly.FindFileOrThrow(resourceName));
    }
}
