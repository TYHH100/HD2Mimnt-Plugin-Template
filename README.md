# HD2Mimnt Plugin Template

这是 [HD2Mimnt](https://github.com/TYHH100/HD2Mimnt) 的模板与示例仓库。

HD2Mimnt 主程序运行在 .NET 10 上，但 DLL 插件作者**不需要安装 .NET 10 SDK**。本仓库的 .NET 模板默认目标为 `net48`，使用 Visual Studio 2022 与 .NET Framework 4.8 targeting pack 即可开发。构建出的 `net48` DLL 仍由管理器的 .NET 10 `HD2Mimnt.PluginHost.exe` 加载，不是在 .NET Framework CLR 中执行。

## 仓库内容

| 路径 | 内容 |
| --- | --- |
| [DotNet/](DotNet/) | 最小 C# 插件模板，默认 `net48`，可额外构建 `net10.0` |
| [docs/API.md](docs/API.md) | 插件 API、manifest、权限、界面与返回值参考 |
| [docs/AI_DEVELOPMENT.md](docs/AI_DEVELOPMENT.md) | 复制模板后直接让 AI 参与开发的说明与提示词 |
| [DotNet/AGENTS.md](DotNet/AGENTS.md) | 模板目录内置的 AI 协作规则 |
| [samples/](samples/README.md) | HelloWorld、AI、主题、WebView2、Lua、混合与安全探针示例 |
| [bootstrap.ps1](bootstrap.ps1) | 将本地 `HD2Mimnt.PluginSDK.*.nupkg` 放入模板包目录 |

## 开始使用

### 方式一：从本仓库创建插件仓库

在 GitHub 页面点击 **Use this template**，创建自己的插件仓库。推荐保留 `DotNet/` 作为起点，也可以从 `samples/` 复制最接近的示例。

### 方式二：本地复制模板

```powershell
Copy-Item -Recurse DotNet MyPlugin
cd MyPlugin
```

### 准备 PluginSDK 包

模板通过 NuGet 包 `HD2Mimnt.PluginSDK` 编译，不引用主仓库源码。

1. 从 HD2Mimnt 的 GitHub Release 下载 `HD2Mimnt.PluginSDK.<版本>.nupkg`。
2. 将包放到 `DotNet/packages/`。
3. 如果 SDK 版本不是模板默认版本，修改 `DotNet/MyPlugin.csproj` 中的 `PluginSdkVersion`，或构建时传入：

```powershell
dotnet build -p:PluginSdkVersion=0.4.0-alpha
```

也可以在仓库根目录运行：

```powershell
./bootstrap.ps1 -SdkPackagePath C:\Downloads\HD2Mimnt.PluginSDK.0.4.0-alpha.nupkg
```

包目录保留在本地且默认不提交；团队内部也可以把同一个包发布到自己的 NuGet feed。

## 构建

### 仅使用 Visual Studio

要求：

- Visual Studio 2022
- .NET Framework 4.8 targeting pack

打开 `DotNet/MyPlugin.csproj`，选择 `Debug` 或 `Release` 构建。安装源为：

```text
DotNet/bin/Debug/net48/manifest.json
```

### 使用 .NET SDK

```powershell
dotnet build DotNet/MyPlugin.csproj -p:TargetFrameworks=net48
dotnet build DotNet/MyPlugin.csproj -p:TargetFrameworks=net10.0
```

## 打包插件

在模板目录运行：

```powershell
./pack.ps1
```

生成的 ZIP 结构：

```text
MyPlugin.zip
├── manifest.json
├── net10.0/
│   └── MyPlugin.dll
└── net48/
    └── MyPlugin.dll
```

HD2Mimnt 按“根目录 → `net10.0/` → `net48/`”的顺序选择入口。只构建 Framework 版本时可运行：

```powershell
./pack.ps1 -Target net48
```

安装时选择 ZIP 解压后的 `manifest.json`，不要只选择单个 DLL。

## 兼容边界

- `net48` 插件仍由 .NET 10 PluginHost 加载。
- WPF、`System.Web`、Remoting 等 .NET Framework 独有 API 不在兼容范围内。
- 第三方托管依赖需要同时兼容 `net48` 与 .NET 10。
- 宿主会从入口所在目录和插件根目录解析托管 DLL；原生依赖不在自动解析承诺内。
- 插件与主程序以同一 Windows 用户身份运行，进程隔离不等于 OS 权限沙箱。

完整 API 见 [docs/API.md](docs/API.md)，管理器侧的插件实现说明见 [HD2Mimnt 插件开发指南](https://github.com/TYHH100/HD2Mimnt/blob/dev/docs/features/PLUGIN_DEVELOPMENT.md)。

## 许可证

本仓库采用 [MIT License](LICENSE)。
