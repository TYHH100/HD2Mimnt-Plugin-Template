# AI 开发指南

本指南帮助插件作者在复制模板后，直接让 AI 参与开发。

- 模板目录内置 [DotNet/AGENTS.md](../DotNet/AGENTS.md) 与 [DotNet/AI_DEVELOPMENT.md](../DotNet/AI_DEVELOPMENT.md)。
- API 契约见 [docs/API.md](API.md)。
- 建议先让 AI 阅读规则和 API，再要求它给出方案，最后分功能实现。
- 完成后必须同时构建 `net48` 与 `net10.0`，运行 `pack.ps1`，并在 HD2Mimnt 中实际安装验收。

可直接使用的初始提示词：

```text
你是 HD2Mimnt 插件开发者。请先阅读当前目录的 AGENTS.md、README.md 和 API 文档，再根据我的需求给出实现方案，不要直接覆盖代码。

默认目标框架保持 net48；net48 插件由 .NET 10 PluginHost 加载，不要使用 WPF、System.Web 或 Remoting。
只通过 PluginSDK 访问管理器能力，权限最小化，不处理 API Key。
修改后同步更新 manifest.json，并运行两种目标框架的构建与打包验证。

我要实现的插件功能是：
【描述功能】
```
