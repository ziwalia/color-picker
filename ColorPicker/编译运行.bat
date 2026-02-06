@echo off
chcp 65001 >nul
echo ====================================
echo    桌面取色器 - 编译并运行
echo ====================================
echo.

REM 查找Visual Studio 2019
set VS_BAT=C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat

if not exist "%VS_BAT%" (
    set VS_BAT=C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat
)

if not exist "%VS_BAT%" (
    echo [错误] 未找到Visual Studio!
    echo.
    echo 请安装 Visual Studio 2019 或 2022
    echo 或修改本脚本中的VS_BAT路径
    echo.
    pause
    exit /b 1
)

echo [提示] 正在设置编译环境...
call "%VS_BAT%" >nul 2>&1

echo [提示] 正在编译...
echo.

cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib 2>&1 | findstr /V "warning"

if errorlevel 1 (
    echo.
    echo [错误] 编译失败！请检查源代码
    pause
    exit /b 1
)

echo.
echo [提示] 清理临时文件...
del *.obj >nul 2>&1

echo.
echo ====================================
echo   编译成功！
echo ====================================
echo.

dir ColorPicker.exe | find "ColorPicker.exe"

echo.
echo [提示] 按任意键运行程序...
pause >nul

start ColorPicker.exe
