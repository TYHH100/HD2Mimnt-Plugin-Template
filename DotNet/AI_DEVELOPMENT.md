# AI 开发说明

本文件是 HD2Mimnt .NET 插件模板的 AI 协作指南。复制模板后，可让 AI 直接在本目录工作。

## 1. 给 AI 的初始提示词

```text
你是 HD2Mimnt 插件开发者。请在当前目录开发一个插件。

先阅读：
1. AGENTS.md
2. README.md
3. ../docs/API.md（如果只复制了 DotNet 文件夹，请阅读 MyPlugin.cs、manifest.json 和 MyPlugin.csproj）

约束：
- 默认目标框架保持 net48，除非我明确要求 net10.0。
- net48 DLL 由 .NET 10 HD2Mimnt.PluginHost.exe 加载，不要使用 WPF、System.Web、Remoting 等 Framework 独有 API。
- 只通过 HD2Mimnt.PluginSDK 暴露的接口访问管理器能力。
- 不要读取或输出 API Key；AI 请求必须走 IPluginAiClient。
- 权限遵循最小授权，ai.use 必须显式声明。
- 修改后同时检查 MyPlugin.cs、manifest.json 和命令声明是否一致。
- 完成后运行构建与打包命令，并报告实际结果。

我要实现的插件功能是：
【在这里描述功能、输入、输出和界面交互】
```

## 2. AI 必须遵守的项目规则

1. **先读现状再修改**：先查看 `MyPlugin.cs`、`manifest.json`、`MyPlugin.csproj`，不要直接覆盖整个文件。
2. **保持默认 net48**：需要现代 .NET API 时再评估 `net10.0`，并说明兼容性影响。
3. **入口与 manifest 同步**：修改入口类型、程序集名、命令名后，必须同步更新 `manifest.json`。
4. **命令声明与实现一致**：每个 `IPluginCommand.Descriptor.Name` 都应在 manifest 中声明。
5. **使用 SDK 服务**：文件、配置、日志和 AI 分别使用 `IPluginStorage`、`IPluginConfiguration`、`IPluginLogger`、`IPluginAiClient`。
6. **不要绕过权限模型**：不要直接访问管理器数据库、配置目录或部署目录。
7. **不要处理密钥**：不要在代码、日志、提示词或结果中读取、保存或回显 API Key。
8. **保持声明式界面**：优先生成 `PluginUiUpdate` 和 manifest `ui` 贡献，不尝试访问 Avalonia 控件。
9. **依赖要兼容**：新增 NuGet 包前确认它支持 `net48` 与 .NET 10。
10. **不要提交构建产物**：不要提交 `bin/`、`obj/`、本地 `packages/*.nupkg` 或生成的 ZIP。

## 3. 推荐开发流程

### 第一步：让 AI 先给方案

```text
先不要改代码。阅读当前模板和 API 文档，给出实现方案：
- 需要哪些命令
- manifest 需要哪些字段和权限
- 是否需要页面、浮窗或 WebView2
- 是否需要 AI、存储或配置
- 是否需要新增依赖
```

### 第二步：分功能实现

```text
按方案逐步实现。每完成一个命令或界面区块就说明修改文件，不要一次重写整个项目。
```

### 第三步：构建验证

```powershell
dotnet build -p:TargetFrameworks=net48
dotnet build -p:TargetFrameworks=net10.0
```

如果只使用 Visual Studio，直接构建 `MyPlugin.csproj`。

### 第四步：打包

```powershell
./pack.ps1
```

检查 ZIP 是否包含：

```text
manifest.json
net10.0/MyPlugin.dll
net48/MyPlugin.dll
```

### 第五步：安装验收

1. 解压 ZIP。
2. 在 HD2Mimnt「设置 → 插件」中选择 `manifest.json`。
3. 授予必要权限。
4. 执行命令，检查日志、界面和返回值。
5. 卸载后确认插件私有数据按预期保留或清理。

## 4. 常用功能提示词

### 新增一个命令

```text
新增一个命令，名称为 summarize，显示名为“生成摘要”。
从 context.Arguments 读取 { text, maxLength }，返回 Markdown 结果。
同步更新 MyPlugin.cs 和 manifest.json，不要新增权限。
```

### 新增一个页面

```text
在 manifest.ui.pages 增加一个页面，包含一个输入框和一个执行按钮。
点击按钮调用现有命令，把结果写入页面下方的 markdown 区块。
```

### 使用私有存储

```text
使用 context.Storage 保存最近一次输入到 last-input.json。
命令执行时读取该文件，并在结果中显示是否存在。
不要访问插件目录之外的文件。
```

### 使用 AI

```text
新增 ai.use 权限和 summarize 命令。
调用 context.AI.CompleteAsync 对用户输入生成三条要点。
AI 不可用或失败时返回明确错误，不要回显密钥或原始供应商错误。
```

### 新增 WebView2 页面

```text
新增 web/index.html、web/app.js、web/styles.css。
manifest 页面使用 kind=webView2，页面通过 window.hd2.invoke 调用现有命令。
保持本地资源，不加载远程脚本或样式。
```

## 5. 验收清单

- [ ] `net48` 构建成功。
- [ ] `net10.0` 构建成功。
- [ ] manifest 的 `id`、`assembly`、`entryType` 与代码一致。
- [ ] 所有命令都在 manifest 中声明。
- [ ] 权限最小化，`ai.use` 未自动授予。
- [ ] 没有硬编码密钥、令牌或用户路径。
- [ ] 没有使用 WPF、`System.Web`、Remoting 等不兼容 API。
- [ ] 插件包包含完整托管依赖，不携带 `HD2Mimnt.PluginSDK.dll`。
- [ ] `pack.ps1` 生成的 ZIP 布局正确。
- [ ] 已在 HD2Mimnt 中实际安装并执行。
