# zju-connect Windows 托盘启动器

为 [zju-connect](https://github.com/Mythologyli/zju-connect) 提供手动启动的 Windows 托盘界面：隐藏命令行窗口，管理启动、停止、重启，并打开日志。

**这是 VBS + PowerShell 源码，不是独立 EXE。** `zju-connect.exe` 是另行下载的上游客户端，不是本项目编译的启动器。本仓库不附带客户端、账号配置或登录会话。

## 功能

- 双击 VBS 显示托盘，随后从右键菜单手动启动客户端。
- 启动、停止、重启当前托盘实例启动的进程；退出托盘时停止该进程。
- 打开标准输出日志、错误日志和程序目录。
- 双击托盘：运行时打开日志，未运行时启动客户端。
- V3 每两秒更新状态，进程退出时静默记录退出码，不再反复显示通知气泡。启动失败仍会显示错误对话框。

## 快速使用

1. 准备 Windows、Windows PowerShell 5.1、Windows Script Host，以及上游的 Windows 版 `zju-connect.exe`。组织策略可能限制脚本运行。
2. 从 [上游 Releases](https://github.com/Mythologyli/zju-connect/releases) 下载匹配系统架构的客户端，按上游文档在本机准备 `config.toml`。
3. 将 `launcher/` 中的 **两份脚本** 复制到客户端的本地目录，与 `zju-connect.exe`、`config.toml` 放在一起。不要把自己的客户端目录上传到 GitHub。
4. 双击 `zju-connect-tray.vbs`，在右下角托盘（也可能在隐藏图标中）右键选择“启动 zju-connect”。

```text
本机安装目录（在仓库之外）/
├── zju-connect-tray.vbs
├── zju-connect-tray.ps1
├── zju-connect.exe       # 自行下载，不入库
├── config.toml           # 自行配置，不入库
└── client_data.json      # 可能由客户端生成，不入库
```

完整安装、排错和检查方法见 [使用说明](docs/installation.md)。

## 文件说明

| 文件 | 用途 |
| --- | --- |
| `launcher/zju-connect-tray.vbs` | 以隐藏窗口方式调用 Windows PowerShell |
| `launcher/zju-connect-tray.ps1` | 托盘菜单、进程管理和日志入口 |
| `.gitignore` | 排除本机配置、会话、日志、密钥及二进制产物 |

公开整理版以本机 V3 脚本为基础，将固定安装路径改为脚本所在目录，并移除状态提示中写死的端口号。未修改 VPN 认证流程。

## 行为与限制

- “运行中”仅表示所启动的进程尚未退出，不代表认证成功或代理可用。
- 只管理当前托盘实例启动的进程，不接管已独立运行的客户端。请避免重复打开托盘启动器。
- 停止操作会终止客户端进程；每次启动会覆盖两份日志。重要诊断信息请先自行保存并脱敏。
- 不配置开机启动；验证码、短信验证等由上游客户端处理。
- VBS 使用当前进程的 `-ExecutionPolicy Bypass` 调用 PowerShell，不会修改系统全局执行策略。请先阅读源码。

## 隐私

不要提交 `config.toml`、`client_data.json`、日志、密码、令牌、验证码、真实账号、个人路径或未脱敏截图。忽略规则不能清除已经进入 Git 历史的内容，也不能代替人工检查。

## 许可与致谢

许可尚待维护者确认，见 [LICENSE](LICENSE)。建议考虑 MIT；确认之前不声明已授予 MIT 许可。许可选择可参考 [GitHub 官方说明](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository)。

本项目是独立的辅助脚本，不是浙江大学或 zju-connect 上游的官方发布。上游客户端及其文档由 [Mythologyli/zju-connect](https://github.com/Mythologyli/zju-connect) 维护，遵循其自身许可；本仓库不重新分发其二进制文件。
