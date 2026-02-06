# 修改 exe 文件时间戳，强制 Windows 刷新图标缓存

$exePath = ".\ColorPicker.exe"

if (Test-Path $exePath) {
    Write-Host "正在刷新图标缓存..." -ForegroundColor Yellow

    # 获取当前文件
    $file = Get-Item $exePath

    # 设置为当前时间（更新时间戳）
    $file.LastWriteTime = Get-Date

    Write-Host "时间戳已更新！" -ForegroundColor Green
    Write-Host ""
    Write-Host "现在请：" -ForegroundColor Cyan
    Write-Host "1. 运行 .\强制清除图标缓存.bat"
    Write-Host "2. 或按 F5 刷新文件夹"
    Write-Host "3. 或改变视图（大图标-小图标-列表）"
} else {
    Write-Host "错误: ColorPicker.exe 不存在！" -ForegroundColor Red
}
