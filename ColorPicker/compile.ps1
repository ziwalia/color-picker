# Color Picker PowerShell 编译脚本

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Color Picker 编译脚本" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# 设置 VS2022 Professional 环境
$vsPath = "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat"

Write-Host "[1/2] 正在加载 Visual Studio 环境..." -ForegroundColor Yellow
cmd /c "`"$vsPath`" && set" | ForEach-Object {
    if ($_ -match '=') {
        $name, $value = $_ -split '=', 2
        Set-Item -Path "env:$name" -Value $value
    }
}

Write-Host "[2/2] 正在编译..." -ForegroundColor Yellow
Write-Host ""

# 编译命令 - 添加 /utf-8 标志
$compileArgs = @(
    "/O2", "/MT", "/EHsc",
    "/DUNICODE", "/D_UNICODE",
    "/utf-8",  # 关键：强制使用UTF-8编码
    "ColorPicker.cpp",
    "/Fe:ColorPicker.exe",
    "/link",
    "/SUBSYSTEM:WINDOWS",
    "user32.lib", "gdi32.lib"
)

& cl.exe $compileArgs

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "====================================" -ForegroundColor Green
    Write-Host "  编译成功！" -ForegroundColor Green
    Write-Host "====================================" -ForegroundColor Green
    Write-Host ""
    
    # 清理临时文件
    Remove-Item *.obj -ErrorAction SilentlyContinue
    
    # 显示文件信息
    Get-Item ColorPicker.exe | Format-List Name, Length, LastWriteTime
    
    Write-Host ""
    Write-Host "按任意键运行程序..." -ForegroundColor Cyan
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    
    Start-Process ColorPicker.exe
} else {
    Write-Host ""
    Write-Host "编译失败！" -ForegroundColor Red
    pause
}
