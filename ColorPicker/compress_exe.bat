@echo off
echo ====================================
echo    Color Picker 压缩工具
echo ====================================
echo.

cd /d "%~dp0"

REM 检查 UPX 是否存在
if exist "upx.exe" (
    echo [找到] UPX 工具
    goto :compress
)

echo [1/2] 正在下载 UPX...
echo.

REM 使用 PowerShell 下载
powershell -Command "& {Invoke-WebRequest -Uri 'https://github.com/upx/upx/releases/download/v4.2.2/upx-4.2.2-win64.zip' -OutFile 'upx.zip'}"

if not exist "upx.zip" (
    echo.
    echo [错误] 下载失败！
    echo.
    echo 请手动下载 UPX:
    echo 1. 访问: https://github.com/upx/upx/releases
    echo 2. 下载 upx-*-win64.zip
    echo 3. 解压并将 upx.exe 放到当前目录
    echo.
    pause
    exit /b 1
)

echo [2/2] 正在解压...
powershell -Command "Expand-Archive -Path 'upx.zip' -DestinationPath '.' -Force"

REM 查找 upx.exe
for /r %%f in (upx.exe) do (
    copy "%%f" "upx.exe" >nul
    goto :found_upx
)

:found_upx
echo.
echo UPX 下载完成！
echo.

:compress
if not exist "ColorPicker.exe" (
    echo [错误] ColorPicker.exe 不存在！
    echo 请先编译程序。
    pause
    exit /b 1
)

echo.
echo ====================================
echo   开始压缩 ColorPicker.exe
echo ====================================
echo.

REM 显示原始大小
for %%A in (ColorPicker.exe) do (
    set original_size=%%~zA
)

echo 原始大小:
dir ColorPicker.exe | find "ColorPicker.exe"
echo.

REM 压缩 (最佳压缩)
upx.exe --ultra-brute --lzma ColorPicker.exe

if errorlevel 1 (
    echo.
    echo [警告] 压缩失败，尝试标准压缩...
    upx.exe --best ColorPicker.exe
)

echo.
echo ====================================
echo   压缩完成！
echo ====================================
echo.

echo 压缩后大小:
dir ColorPicker.exe | find "ColorPicker.exe"
echo.

REM 计算压缩率
for %%A in (ColorPicker.exe) do (
    set compressed_size=%%~zA
)

echo 按任意键退出...
pause >nul
