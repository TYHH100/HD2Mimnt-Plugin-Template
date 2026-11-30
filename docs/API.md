# HD2Mimnt Plugin API

本文对应 `HD2Mimnt.PluginSDK` 1.5 契约。SDK 包同时提供 `net10.0` 与 `net48`，但两种插件都由 .NET 10 `HD2Mimnt.PluginHost.exe` 加载。

## 1. 插件运行模型

- 插件程序集运行在独立宿主进程中，不加载进管理器 UI 进程。
- 宿主按需启动：安装、启用或打开插件页面不会启动宿主；第一次执行命令时才启动。
- `IPlugin.InitializeAsync` 在首次命令执行前调用，`ShutdownAsync` 在宿主退出前调用。
- manifest 中的界面贡献由管理器静态解析，不依赖插件进程启动。
- 权限约束的是经 SDK 暴露的能力；插件与主程序同用户同权限，进程边界不等于 OS 沙箱。

## 2. 最小插件

```csharp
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
```

对应 manifest：

```json
{
  "id": "com.example.myplugin",
  "name": "My Plugin",
  "version": "1.0.0",
  "apiVersion": "1.5.0",
  "assembly": "MyPlugin.dll",
  "entryType": "MyPlugin.MyPlugin",
  "commands": [
    { "name": "hello", "displayName": "Say hello" }
  ]
}
```

## 3. IPlugin

```csharp
public interface IPlugin
{
    PluginManifest Manifest { get; }
    Task InitializeAsync(IPluginContext context, CancellationToken cancellationToken = default);
    Task ShutdownAsync(CancellationToken cancellationToken = default);
}
```

- `Manifest`：插件身份、入口与权限声明。
- `InitializeAsync`：首次命令执行前调用；不要假设应用刚启动。
- `ShutdownAsync`：释放插件持有的资源。

`IModPlugin`、`IDeploymentPlugin`、`IAnalysisPlugin` 目前只有接口定义，导入、部署和分析主流程尚未调用。

## 4. IPluginCommand

```csharp
public interface IPluginCommand
{
    PluginCommandDescriptor Descriptor { get; }
    Task<PluginResult> ExecuteAsync(PluginCommandContext context, CancellationToken cancellationToken = default);
}
```

宿主扫描程序集内所有非抽象 `IPluginCommand` 实现，并按 `Descriptor.Name` 分发。manifest 的 `commands` 是界面声明，必须与程序集实现一致。

### PluginCommandDescriptor

| 字段 | 说明 |
| --- | --- |
| `Name` | 稳定命令名，忽略大小写，插件内唯一 |
| `DisplayName` | 界面显示名 |
| `Description` | 可选说明 |
| `RequiredPermission` | 可选权限标识 |
| `Placement` | `pluginPage`、`modContextMenu`、`mainMenu`、`libraryToolbar` |

### PluginCommandContext

| 成员 | 说明 |
| --- | --- |
| `Logger` | 回传管理器日志 |
| `Storage` | 插件私有文件存储 |
| `Configuration` | 插件私有配置 |
| `Arguments` | 调用方传入的原始 JSON 字符串 |
| `AI` | 受限 AI 代理；未授权时返回不可用结果 |

## 5. PluginResult

```csharp
PluginResult.Ok("完成");
PluginResult.Ok("完成", PluginUiUpdate.Replace(block));
PluginResult.Ok("加载完成", ui: null, data: JsonSerializer.SerializeToElement(new { count = 3 }));
PluginResult.Fail("失败原因");
```

| 字段 | 说明 |
| --- | --- |
| `Success` | 是否成功 |
| `Message` | 成功提示或普通结果文本 |
| `Error` | 失败原因 |
| `Metadata` | 附加键值元数据 |
| `Ui` | 声明式界面增量更新 |
| `Data` | WebView2 等富界面使用的结构化 JSON |

结果文本按 Markdown 渲染。所有插件输出都会经过密钥扫描。

## 6. IPluginContext 服务

### IPluginLogger

```csharp
context.Logger.Info("信息");
context.Logger.Warning("警告");
context.Logger.Error("错误", exception);
context.Logger.Debug("调试");
```

### IPluginStorage

```csharp
var directory = context.Storage.GetDataDirectory();
await context.Storage.WriteFileAsync("state.json", content, cancellationToken);
var text = await context.Storage.ReadFileAsync("state.json", cancellationToken);
var exists = context.Storage.FileExists("state.json");
await context.Storage.DeleteFileAsync("state.json", cancellationToken);
```

路径被限制在插件私有数据目录内。

### IPluginConfiguration

```csharp
var value = context.Configuration.Get("key");
await context.Configuration.SetAsync("key", "value", cancellationToken);
var keys = context.Configuration.GetKeys();
await context.Configuration.DeleteAsync("key", cancellationToken);
```

### IPluginAiClient

```csharp
if (await context.AI.IsAvailableAsync(cancellationToken))
{
    var result = await context.AI.CompleteAsync(
        "把这段说明压缩成三条要点",
        new PluginAiOptions { SystemPrompt = "你是模组说明编辑。" },
        cancellationToken);
}
```

AI 请求由主程序代发，插件拿不到 API Key。manifest 必须声明 `ai.use`，且用户必须显式授权。

## 7. manifest.json

| 字段 | 必填 | 说明 |
| --- | --- | --- |
| `id` | 是 | 稳定字符串 ID，只允许 ASCII 字母、数字、点、下划线、连字符 |
| `name` | 是 | 显示名 |
| `version` | 是 | 2–4 段数字版本，如 `1.0.0` |
| `author` / `description` | 否 | 作者与说明 |
| `apiVersion` | 建议 | SDK 契约版本，主版本不兼容时拒绝安装 |
| `runtime` | 否 | 元数据，如 `net10.0` / `net48`；不参与入口选择 |
| `permissionMode` | 否 | `Sandbox`（默认）或 `FullAccess` |
| `requestedPermissions` | 否 | 请求的权限标识列表 |
| `commands` | 否 | 命令界面声明 |
| `ui` | 否 | 页面、浮窗、菜单与主题贡献 |
| `kind` | 否 | `dotnet`（默认）、`lua`、`web` |
| `script` | Lua 必填 | Lua 入口文件 |
| `assembly` / `entryType` | dotnet 必填 | 程序集文件名与入口类型全名；混合 Lua 可选 `assembly` |

字段大小写不敏感，允许注释与尾逗号，枚举可写字符串或数字。

## 8. 权限

| 标识 | 能力 |
| --- | --- |
| `mods.read` | 读取模组信息 |
| `mods.write` | 修改模组 |
| `storage.read` | 读取插件存储 |
| `storage.write` | 写入插件存储 |
| `config.write` | 修改插件配置 |
| `network` | 网络能力 |
| `ai.use` | 使用主程序 AI 代理 |
| `ui.theme` | 应用插件主题 |

`ai.use` 不会随安装自动授予，必须由用户在权限对话框中主动勾选。`Sandbox` 与 `FullAccess` 约束 SDK 调用，不等同于操作系统权限隔离。

## 9. 声明式界面

### PluginUiContributions

```csharp
Ui = new PluginUiContributions
{
    Pages =
    {
        new PluginPageContribution
        {
            Id = "home",
            Title = "首页",
            Blocks =
            {
                new PluginUiBlock { Type = PluginUiBlockTypes.Markdown, Text = "**Hello**" }
            }
        }
    },
    Dialogs =
    {
        new PluginDialogContribution { Id = "quick", Title = "快速操作" }
    },
    Menus =
    {
        new PluginMenuContribution
        {
            Id = "open-quick",
            Placement = PluginCommandPlacements.MainMenu,
            Label = "快速操作",
            Dialog = "quick"
        }
    }
};
```

### 区块类型

`markdown`、`text`、`heading`、`divider`、`notice`、`facts`、`list`、`input`、`switch`、`slider`、`actions`。

### 命令与界面交互

```csharp
return PluginResult.Ok(null, new PluginUiUpdate
{
    Mode = PluginUiUpdateModes.Replace,
    TargetId = "result",
    Blocks =
    {
        new PluginUiBlock
        {
            Id = "result",
            Type = PluginUiBlockTypes.Markdown,
            Text = "已完成"
        }
    }
});
```

界面动作通过 manifest 中的 `command` 调用插件命令，参数包含：

```json
{
  "ui": {
    "pluginId": "com.example.myplugin",
    "surfaceId": "home",
    "actionId": "run",
    "values": { "text": "用户输入" }
  }
}
```

## 10. WebView2 页面

manifest 页面声明：

```json
{
  "ui": {
    "pages": [{
      "id": "dashboard",
      "title": "仪表盘",
      "kind": "webView2",
      "entry": "web/index.html",
      "keepAlive": true,
      "fillWindow": true
    }]
  }
}
```

页面脚本调用：

```js
const result = await window.hd2.invoke('dashboard', { name: 'Helldiver' });
```

纯 `web` 插件没有命令运行时；需要调用管理器能力时使用 `dotnet`、`lua` 或混合插件。

## 11. Lua 与混合插件

- `kind: "lua"`：入口为 `script`，无需编译。
- 混合插件：`kind: "lua"` 且填写 `assembly`，DLL 作为命令库加载。
- Lua 通过 `hd2.dll.call("command-name", args)` 调用 DLL 中的 `IPluginCommand`。
- Lua 没有 `io`、`os`、`debug`、`loadfile`、`package`，模块加载限定在插件目录内。

## 12. 插件包布局

```text
MyPlugin/
├── manifest.json
├── net10.0/
│   ├── MyPlugin.dll
│   └── Dependencies.dll
└── net48/
    ├── MyPlugin.dll
    └── Dependencies.dll
```

入口选择顺序：根目录 → `net10.0/` → `net48/`。安装时记录实际选中入口与 manifest 的 SHA-256；不要安装后替换入口文件。

## 13. 版本与兼容

- `PluginSdkInfo.Version` 是当前契约版本。
- manifest 的 `apiVersion` 主版本高于宿主时拒绝安装。
- SDK 不单独拉分支；需要并行维护旧契约时使用发布标签和对应 NuGet 包。
- `net48` 只是编译目标，不代表支持 WPF、`System.Web`、Remoting 等 Framework 独有 API。
