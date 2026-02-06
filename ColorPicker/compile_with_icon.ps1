# Color Picker 编译脚本（带图标）

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Color Picker 编译脚本（带图标）" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# 设置 VS2022 Professional 环境
$vsPath = "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat"

Write-Host "[1/3] 正在加载 Visual Studio 环境..." -ForegroundColor Yellow
cmd /c "`"$vsPath`" && set" | ForEach-Object {
    if ($_ -match '=') {
        $name, $value = $_ -split '=', 2
        Set-Item -Path "env:$name" -Value $value
    }
}

Write-Host "[2/3] 正在编译资源文件..." -ForegroundColor Yellow

# 编译资源文件
& rc.exe resource.rc

if ($LASTEXITCODE -ne 0) {
    Write-Host "警告: 资源编译失败，将不包含图标编译" -ForegroundColor Yellow
    $hasResource = $false
} else {
    Write-Host "资源编译成功" -ForegroundColor Green
    $hasResource = $true
}

Write-Host "[3/3] 正在编译程序..." -ForegroundColor Yellow
Write-Host ""

# 编译命令 - 添加 /utf-8 标志
if ($hasResource) {
    $compileArgs = @(
        "/O2", "/MT", "/EHsc",
        "/DUNICODE", "/D_UNICODE",
        "/utf-8",
        "ColorPicker.cpp",
        "resource.res",  # 包含资源文件
        "/Fe:ColorPicker.exe",
        "/link",
        "/SUBSYSTEM:WINDOWS",
        "user32.lib", "gdi32.lib"
    )
} else {
    $compileArgs = @(
        "/O2", "/MT", "/EHsc",
        "/DUNICODE", "/D_UNICODE",
        "/utf-8",
        "ColorPicker.cpp",
        "/Fe:ColorPicker.exe",
        "/link",
        "/SUBSYSTEM:WINDOWS",
        "user32.lib", "gdi32.lib"
    )
}

& cl.exe $compileArgs

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "====================================" -ForegroundColor Green
    Write-Host "  编译成功！" -ForegroundColor Green
    Write-Host "====================================" -ForegroundColor Green
    Write-Host ""

    # 清理临时文件
    Remove-Item *.obj, *.res -ErrorAction SilentlyContinue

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
