using System.Threading;
using System.Threading.Tasks;
using HD2Mimnt.PluginSDK;

namespace MyPlugin;

public sealed class MyPlugin : IPlugin
{
    public PluginManifest Manifest { get; } = new()
    {
        Id = "com.example.myplugin",
        Name = "My Plugin",
        Version = "1.0.0",
        ApiVersion = PluginSdkInfo.Version,
        Assembly = "MyPlugin.dll",
        EntryType = typeof(MyPlugin).FullName!
    };

    public Task InitializeAsync(IPluginContext context, CancellationToken cancellationToken = default)
        => Task.CompletedTask;

    public Task ShutdownAsync(CancellationToken cancellationToken = default)
        => Task.CompletedTask;
}

public sealed class HelloCommand : IPluginCommand
{
    public PluginCommandDescriptor Descriptor { get; } = new()
    {
        Name = "hello",
        DisplayName = "Say hello"
    };

    public Task<PluginResult> ExecuteAsync(PluginCommandContext context, CancellationToken cancellationToken = default)
        => Task.FromResult(PluginResult.Ok("Hello from a .NET plugin!"));
}
