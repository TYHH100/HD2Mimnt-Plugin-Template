# Samples

The samples are complete installable plugin directories. Build the compiled samples first, then install the `manifest.json` from the corresponding output directory.

| Sample | Demonstrates |
| --- | --- |
| `HelloWorld` | Minimal `IPlugin` and `IPluginCommand`; builds `net10.0` and `net48` |
| `AiSummarizer` | `ai.use` permission, AI broker, menus, page and dialog contributions |
| `ThemeShowcase` | `ui.theme` permission and declarative theme tokens |
| `WebUiDashboard` | WebView2 page and `window.hd2.invoke` structured results |
| `WebUiStatic` | Pure web plugin with no DLL or script runtime |
| `LuaModCheck` | Pure Lua plugin with storage and declarative UI |
| `LuaHybrid` | Lua orchestration with a compiled command library |
| `SandboxProbe` | Script-layer sandbox boundary checks |
| `EscapeProbe` | Process-layer boundary checks under the current same-user model |

See the [API reference](../docs/API.md) for the contracts used by these samples.
