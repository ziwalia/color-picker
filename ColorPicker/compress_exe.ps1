# Color Picker 压缩脚本（使用 UPX）

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Color Picker 压缩工具" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

$upxUrl = "https://github.com/upx/upx/releases/download/v4.2.2/upx-4.2.2-win64.zip"
$upxExe = ".\upx.exe"

# 检查 UPX 是否存在
if (!(Test-Path $upxExe)) {
    Write-Host "[1/3] 正在下载 UPX..." -ForegroundColor Yellow

    try {
        Invoke-WebRequest -Uri $upxUrl -OutFile "upx.zip" -UseBasicParsing
        Write-Host "下载完成，正在解压..." -ForegroundColor Green

        Expand-Archive -Path "upx.zip" -DestinationPath "." -Force

        # 查找并复制 upx.exe
        Get-ChildItem -Recurse -Filter "upx.exe" | Select-Object -First 1 | ForEach-Object {
            Copy-Item $_.FullName -Destination "upx.exe"
        }

        Remove-Item "upx.zip" -Force
        Remove-Item "upx-*" -Recurse -Force -ErrorAction SilentlyContinue

        Write-Host "UPX 安装成功！" -ForegroundColor Green
    } catch {
        Write-Host ""
        Write-Host "下载失败！请手动下载 UPX:" -ForegroundColor Red
        Write-Host "1. 访问: https://github.com/upx/upx/releases"
        Write-Host "2. 下载 upx-*-win64.zip"
        Write-Host "3. 解压并将 upx.exe 放到当前目录"
        Write-Host ""
        pause
        exit 1
    }
}

# 检查程序是否存在
if (!(Test-Path "ColorPicker.exe")) {
    Write-Host "[错误] ColorPicker.exe 不存在！" -ForegroundColor Red
    Write-Host "请先编译程序。" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "[2/3] 显示原始文件信息..." -ForegroundColor Yellow
Write-Host ""
$originalSize = (Get-Item ColorPicker.exe).Length
Write-Host "原始大小: $([math]::Round($originalSize/1KB, 2)) KB ($originalSize 字节)"
Write-Host ""

Write-Host "[3/3] 正在压缩（最高压缩率）..." -ForegroundColor Yellow
Write-Host "这可能需要几秒钟..." -ForegroundColor Cyan
Write-Host ""

# 压缩命令（极限压缩）
& ".\upx.exe" --ultra-brute --lzma "ColorPicker.exe"

if ($LASTEXITCODE -eq 0) {
    $compressedSize = (Get-Item ColorPicker.exe).Length
    $ratio = [math]::Round((1 - $compressedSize / $originalSize) * 100, 2)

    Write-Host ""
    Write-Host "====================================" -ForegroundColor Green
    Write-Host "  压缩成功！" -ForegroundColor Green
    Write-Host "====================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "原始大小: $([math]::Round($originalSize/1KB, 2)) KB"
    Write-Host "压缩后:   $([math]::Round($compressedSize/1KB, 2)) KB"
    Write-Host "压缩率:   $ratio%"
    Write-Host "节省空间: $([math]::Round(($originalSize - $compressedSize)/1KB, 2)) KB"
    Write-Host ""

    Get-Item ColorPicker.exe | Format-List Name, Length, LastWriteTime

    Write-Host ""
    Write-Host "提示: 如需解压，运行: upx.exe -d ColorPicker.exe" -ForegroundColor Cyan
} else {
    Write-Host ""
    Write-Host "压缩失败，尝试标准压缩..." -ForegroundColor Yellow

    & ".\upx.exe" --best "ColorPicker.exe"

    if ($LASTEXITCODE -eq 0) {
        Write-Host "标准压缩成功！" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "按任意键退出..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
