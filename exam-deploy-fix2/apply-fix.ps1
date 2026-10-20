param(
    [string]$TomcatHome = "E:\tomcat9\tomcat9\apache-tomcat-9.0.122"
)
$ErrorActionPreference = "Stop"
$src = Join-Path $PSScriptRoot "exam"
$webapps = Join-Path $TomcatHome "webapps"
$dst = Join-Path $webapps "exam"
$rmCmd = "Remove-Item"

Write-Host "== 上机考试管理系统 部署修复 ==" -ForegroundColor Cyan
if (-not (Test-Path $src)) { throw "补丁目录中缺少 exam 文件夹：$src" }
if (-not (Test-Path $TomcatHome)) { throw "Tomcat 目录不存在：$TomcatHome（可修改脚本第一行参数）" }

$env:CATALINA_HOME = $TomcatHome
$env:CATALINA_BASE = $TomcatHome
if (-not $env:JAVA_HOME -or -not (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
    $env:JAVA_HOME = "E:\jdk\jdk-17.0.19+10"
}

$shutdown = Join-Path $TomcatHome "bin\shutdown.bat"
if (Test-Path $shutdown) {
    Write-Host "1) 停止 Tomcat..."
    Push-Location (Join-Path $TomcatHome "bin")
    try { & ".\shutdown.bat" | Out-Null } finally { Pop-Location }
    Start-Sleep -Seconds 5
}

if (Test-Path $dst) {
    $bak = "$dst.bak_" + (Get-Date -Format "yyyyMMdd_HHmmss")
    Write-Host "2) 备份旧应用 -> $bak"
    Move-Item -LiteralPath $dst -Destination $bak
}

Write-Host "3) 复制修复后的应用..."
Copy-Item -LiteralPath $src -Destination $webapps -Recurse -Force

$work = Join-Path $TomcatHome "work\Catalina\localhost\exam"
if (Test-Path $work) {
    Write-Host "4) 清理 JSP 缓存..."
    & $rmCmd -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "5) 启动 Tomcat..."
$env:CATALINA_HOME = $TomcatHome
$env:CATALINA_BASE = $TomcatHome
if (-not $env:JAVA_HOME -or -not (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
    $env:JAVA_HOME = "E:\jdk\jdk-17.0.19+10"
}
Push-Location (Join-Path $TomcatHome "bin")
try {
    & ".\startup.bat" | Out-Null
} finally {
    Pop-Location
}
Start-Sleep -Seconds 15
$ok = $false
try { $ok = (Test-NetConnection 127.0.0.1 -Port 8080 -WarningAction SilentlyContinue).TcpTestSucceeded } catch {}
if (-not $ok) {
    Write-Host "警告：8080 端口尚未监听，Tomcat 可能启动失败。" -ForegroundColor Red
    Write-Host "请查看日志：$TomcatHome\logs\catalina.*.log" -ForegroundColor Yellow
} else {
    Write-Host "Tomcat 已开始监听 8080。" -ForegroundColor Green
}

Write-Host ""
Write-Host "完成！请等待约 20 秒，然后浏览器访问：" -ForegroundColor Green
Write-Host "  http://localhost:8080/exam/" -ForegroundColor Yellow
Write-Host "并务必按 Ctrl+F5 强制刷新。管理员：admin / admin123" -ForegroundColor Green
