# 安装与使用

## 安装

1. 选择一个可写的本地安装目录，建议位于源码仓库之外。
2. 从 [zju-connect 官方仓库](https://github.com/Mythologyli/zju-connect) 的 Releases 下载适合本机的 Windows 客户端；按照上游说明准备本机配置。不要将密码写入本项目的脚本。
3. 将 `launcher/zju-connect-tray.vbs` 和 `launcher/zju-connect-tray.ps1` 复制到该目录，与 `zju-connect.exe`、`config.toml` 并列。
4. 保留 PowerShell 脚本的 UTF-8 BOM 编码，以便 Windows PowerShell 5.1 正确读取中文。
5. 双击 VBS，从托盘菜单手动启动客户端。

默认 `$ZjuDir = $PSScriptRoot`，即 PowerShell 脚本所在目录。若将启动器和客户端分开放置，可仅在本地副本中修改脚本顶部的 `$ZjuDir`；不要提交包含个人路径的副本。

## 菜单

| 操作 | 行为 |
| --- | --- |
| 启动 | 隐藏窗口运行客户端，将输出重定向到两份日志 |
| 停止 | 终止该托盘实例启动的进程 |
| 重启 | 停止后再次启动 |
| 打开运行日志 / 错误日志 | 使用记事本查看本机日志 |
| 打开程序目录 | 使用资源管理器打开安装目录 |
| 退出托盘程序 | 停止所管理的进程并退出托盘 |

日志为安装目录下的 `zju-connect.log` 和 `zju-connect-error.log`，可能包含敏感信息，每次启动会覆盖。提交问题时请手动脱敏。

## 排错

- 提示找不到文件：确认 EXE、配置和两份脚本的布局，或检查 `$ZjuDir`。
- 找不到托盘：检查任务栏隐藏图标；确认未被组织策略禁用 Windows Script Host 或 PowerShell。
- VBS 没有反应：在安装目录的终端运行以下命令查看脚本错误。该命令会启动托盘；它本身不会自动启动 VPN。

```powershell
powershell.exe -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File .\zju-connect-tray.ps1
```

- 客户端立即退出：查看本机两份日志，依据上游文档检查配置、网络和认证流程。
- 托盘显示运行但无法访问：此状态只检查进程。需要另行检查实际配置的代理端口及目标服务。
- V3 的后台状态检查不会弹出退出通知；点击启动时发生的错误仍会显示一次对话框。

## 本机验收

用自己的本机配置依次验证：打开托盘、启动、停止、重新启动、查看两份日志、退出托盘。确认客户端停止后不再重复出现退出通知；确认退出托盘会结束它启动的客户端。不要同时运行多个托盘实例。

公开整理版目前只做过源码静态检查与忽略规则验证，尚未使用真实 RVPN 凭据做连接测试。
