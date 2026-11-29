# 发布前检查

仓库账号或组织、仓库名、可见性以及最终许可须由维护者确认。本地整理不代表已经发布到 GitHub。

1. 检查待提交文件只包含 README、LICENSE、忽略与编码规则、两份脚本及文档。
2. 不上传整个客户端安装目录、任何 EXE、配置、会话文件、日志或截图。
3. 检查 `git status --short` 和 `git diff --cached`，确认无账号、密码或个人路径。
4. 在 GitHub 的新建仓库页面选择已确认的 Owner、名称与 Public / Private。若要推送现有本地历史，创建空仓库，不额外初始化 README 或许可。
5. 使用 GitHub 显示的 HTTPS 仓库地址，在本地设置 remote 并推送 `main`。不要把密码或访问令牌写进仓库地址。

```powershell
git remote add origin https://github.com/OWNER/REPOSITORY.git
git push -u origin main
```

`OWNER` 和 `REPOSITORY` 是示意占位符，必须先替换为维护者确认的目标。认证由 Git Credential Manager 或 GitHub 登录流程处理，不把凭据写入文件或聊天。

`.gitignore` 对已经跟踪的敏感文件无效。若敏感信息曾被提交，先停止发布并清理历史；泄露的凭据应作废后重新生成。
