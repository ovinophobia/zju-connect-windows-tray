$ErrorActionPreference = "Stop"
$ZjuDir = $PSScriptRoot
$Exe = Join-Path $ZjuDir "zju-connect.exe"
$Config = Join-Path $ZjuDir "config.toml"
$Log = Join-Path $ZjuDir "zju-connect.log"
$ErrorLog = Join-Path $ZjuDir "zju-connect-error.log"

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

foreach ($p in @($Exe, $Config)) {
    if (-not (Test-Path -LiteralPath $p)) {
        [System.Windows.Forms.MessageBox]::Show("找不到文件：`r`n$p`r`n`r`n请检查脚本顶部的 `$ZjuDir 路径。", "zju-connect 托盘启动器") | Out-Null
        exit 1
    }
}

$script:Proc = $null
$script:LastExit = $null
$script:Closing = $false

$notify = New-Object System.Windows.Forms.NotifyIcon
$notify.Visible = $true
$notify.Icon = [System.Drawing.SystemIcons]::Warning
$notify.Text = "zju-connect：未启动"

$menu = New-Object System.Windows.Forms.ContextMenuStrip
$start = $menu.Items.Add("启动 zju-connect")
$stop = $menu.Items.Add("停止 zju-connect")
$restart = $menu.Items.Add("重启 zju-connect")
[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
$openLog = $menu.Items.Add("打开运行日志")
$openErr = $menu.Items.Add("打开错误日志")
$openDir = $menu.Items.Add("打开程序目录")
[void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
$status = $menu.Items.Add("状态：未启动")
$status.Enabled = $false
$exit = $menu.Items.Add("退出托盘程序")
$notify.ContextMenuStrip = $menu

function Is-ZjuRunning {
    return ($null -ne $script:Proc -and -not $script:Proc.HasExited)
}
function Refresh-Status {
    if (Is-ZjuRunning) {
        $notify.Icon = [System.Drawing.SystemIcons]::Information
        $notify.Text = "zju-connect：运行中"
        $status.Text = "状态：运行中（PID $($script:Proc.Id)）"
        $start.Enabled = $false
        $stop.Enabled = $true
        $restart.Enabled = $true
    } else {
        $notify.Icon = [System.Drawing.SystemIcons]::Warning
        if ($null -ne $script:LastExit) {
            $notify.Text = "zju-connect：已退出"
            $status.Text = "状态：已退出（代码 $script:LastExit）"
        } else {
            $notify.Text = "zju-connect：未启动"
            $status.Text = "状态：未启动"
        }
        $start.Enabled = $true
        $stop.Enabled = $false
        $restart.Enabled = $false
    }
}
function Start-Zju {
    if (Is-ZjuRunning) { return }
    try {
        "===== 启动 $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') =====" | Out-File -FilePath $Log -Encoding utf8
        "===== 启动 $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') =====" | Out-File -FilePath $ErrorLog -Encoding utf8
        $script:Proc = Start-Process -FilePath $Exe `
            -ArgumentList @("-config", "`"$Config`"") `
            -WorkingDirectory $ZjuDir -WindowStyle Hidden -PassThru `
            -RedirectStandardOutput $Log -RedirectStandardError $ErrorLog
        $script:LastExit = $null
        Start-Sleep -Milliseconds 800
        if ($script:Proc.HasExited) {
            $script:LastExit = $script:Proc.ExitCode
            [System.Windows.Forms.MessageBox]::Show("zju-connect 启动后立即退出。请查看运行日志和错误日志。", "启动失败") | Out-Null
        }
    } catch {
        [System.Windows.Forms.MessageBox]::Show("启动失败：`r`n$($_.Exception.Message)", "zju-connect") | Out-Null
    }
    Refresh-Status
}
function Stop-Zju {
    if (Is-ZjuRunning) {
        try {
            $script:Proc.Kill()
            $script:Proc.WaitForExit(5000) | Out-Null
            $script:LastExit = $script:Proc.ExitCode
        } catch {
            [System.Windows.Forms.MessageBox]::Show("停止失败：`r`n$($_.Exception.Message)", "zju-connect") | Out-Null
        }
    }
    Refresh-Status
}

$start.Add_Click({ Start-Zju })
$stop.Add_Click({ Stop-Zju })
$restart.Add_Click({ Stop-Zju; Start-Sleep -Milliseconds 500; Start-Zju })
$openLog.Add_Click({
    if (-not (Test-Path $Log)) { New-Item -ItemType File -Path $Log -Force | Out-Null }
    Start-Process notepad.exe -ArgumentList "`"$Log`""
})
$openErr.Add_Click({
    if (-not (Test-Path $ErrorLog)) { New-Item -ItemType File -Path $ErrorLog -Force | Out-Null }
    Start-Process notepad.exe -ArgumentList "`"$ErrorLog`""
})
$openDir.Add_Click({ Start-Process explorer.exe -ArgumentList "`"$ZjuDir`"" })
$exit.Add_Click({
    $script:Closing = $true
    Stop-Zju
    $notify.Visible = $false
    $notify.Dispose()
    $timer.Stop()
    $timer.Dispose()
    [System.Windows.Forms.Application]::Exit()
})

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 2000
$timer.Add_Tick({
    if ($null -ne $script:Proc -and $script:Proc.HasExited -and $null -eq $script:LastExit) {
        # Record unexpected exit silently. Repeated Windows notification popups are intentionally disabled.
        $script:LastExit = $script:Proc.ExitCode
    }
    Refresh-Status
})
$timer.Start()

$notify.Add_DoubleClick({
    if (Is-ZjuRunning) {
        if (-not (Test-Path $Log)) { New-Item -ItemType File -Path $Log -Force | Out-Null }
        Start-Process notepad.exe -ArgumentList "`"$Log`""
    } else {
        Start-Zju
    }
})

Refresh-Status
# 托盘控制器启动后，zju-connect 默认不自动启动；由用户从托盘菜单手动启动。
[System.Windows.Forms.Application]::Run()
if (-not $script:Closing) { Stop-Zju }
$notify.Visible = $false
$notify.Dispose()
