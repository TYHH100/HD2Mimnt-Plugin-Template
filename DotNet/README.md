# DotNet 插件模板

这是 HD2Mimnt 的最小 C# 插件模板，默认目标为 `net48`。作者只需 Visual Studio 2022 与 .NET Framework 4.8 targeting pack，不需要安装 .NET 10 SDK。

`net48` DLL 仍由管理器的 .NET 10 `HD2Mimnt.PluginHost.exe` 加载，不是在 .NET Framework CLR 中执行。

## 1. 准备 SDK 包

将 `HD2Mimnt.PluginSDK.<版本>.nupkg` 放到本目录的 `packages/` 中。也可以从仓库根目录运行：

```powershell
./bootstrap.ps1 -SdkPackagePath C:\Downloads\HD2Mimnt.PluginSDK.0.4.0-alpha.nupkg
```

默认 SDK 版本为 `0.4.0-alpha`。使用其它版本时修改 `MyPlugin.csproj` 的 `PluginSdkVersion`，或构建时传入：

```powershell
dotnet build -p:PluginSdkVersion=0.4.0-alpha
```

## 2. 修改插件

- `MyPlugin.cs`：实现 `IPlugin` 与 `IPluginCommand`。
- `manifest.json`：声明插件 ID、入口程序集、入口类型、命令与权限。
- API 细节见 [docs/API.md](../docs/API.md)。

## 3. 构建

### Visual Studio

打开 `MyPlugin.csproj`，直接构建。安装源：

```text
bin/Debug/net48/manifest.json
```

### .NET SDK

```powershell
dotnet build -p:TargetFrameworks=net48
dotnet build -p:TargetFrameworks=net10.0
```

## 4. 打包

```powershell
./pack.ps1
```

生成同时包含 `net10.0/` 与 `net48/` 的 ZIP。管理器优先选择 `net10.0/`，其次选择 `net48/`。

只生成 Framework 包：

```powershell
./pack.ps1 -Target net48
```

安装时选择 ZIP 解压后的 `manifest.json`，不要只复制单个 DLL。

## 5. 兼容边界

- WPF、`System.Web`、Remoting 等 Framework 独有 API 不在兼容范围内。
- 第三方托管依赖需要兼容 `net48` 与 .NET 10。
- 宿主自动解析入口目录和插件根目录中的托管 DLL；原生依赖不在自动解析承诺内。
- 插件与主程序以同一 Windows 用户身份运行，进程隔离不等于 OS 权限沙箱。
- `HD2Mimnt.PluginSDK.dll` 由宿主提供，插件包不需要携带。
