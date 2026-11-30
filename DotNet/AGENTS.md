# AGENTS.md

本目录是 HD2Mimnt .NET 插件模板。处理本目录代码时遵守以下规则。

- 默认目标框架为 `net48`；只有明确需要时才改为或增加 `net10.0`。
- `net48` 插件由 .NET 10 `HD2Mimnt.PluginHost.exe` 加载，不使用 WPF、`System.Web`、Remoting 等 Framework 独有 API。
- 先阅读 `AI_DEVELOPMENT.md`、`README.md`、`MyPlugin.cs` 和 `manifest.json`。
- 只通过 `HD2Mimnt.PluginSDK` 访问日志、存储、配置、AI 和界面能力。
- 不读取、保存或回显 API Key；AI 请求必须走 `IPluginAiClient`。
- 权限遵循最小授权；`ai.use` 必须显式声明。
- 修改入口类型、程序集名、命令名或权限后，同步更新 `manifest.json`。
- 新增依赖前确认兼容 `net48` 与 .NET 10。
- 不提交 `bin/`、`obj/`、本地 `packages/*.nupkg` 或生成的 ZIP。
- 修改后运行 `dotnet build -p:TargetFrameworks=net48`、`dotnet build -p:TargetFrameworks=net10.0` 和 `./pack.ps1`，报告实际结果。
