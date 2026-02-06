# PowerShell编译脚本
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  桌面取色器 - 编译脚本" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# 设置VS环境
$vsPath = "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat"

if (!(Test-Path $vsPath)) {
    Write-Host "[错误] 未找到Visual Studio 2019" -ForegroundColor Red
    Write-Host "请修改脚本中的路径或手动编译" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "[1/3] 设置编译环境..." -ForegroundColor Green
cmd /c "`"$vsPath`" >nul 2>&1 && set" | ForEach-Object {
    if ($_ -match '(.*?)=(.*)') {
        [Environment]::SetEnvironmentVariable($matches[1], $matches[2])
    }
}

Write-Host "[2/3] 编译中..." -ForegroundColor Green
Write-Host ""

$compileCmd = "cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib"

$output = cmd /c "call `"$vsPath`" >nul 2>&1 && cd /d `"$PWD`" && $compileCmd 2>&1"
Write-Host $output

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "[错误] 编译失败!" -ForegroundColor Red
    pause
    exit 1
}

Write-Host "[3/3] 清理临时文件..." -ForegroundColor Green
Remove-Item *.obj -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  编译成功!" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

Get-Item ColorPicker.exe | Format-Table Name, Length -AutoSize

Write-Host ""
Write-Host "按任意键运行程序..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

Start-Process ColorPicker.exe
