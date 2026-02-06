@echo off
echo ====================================
echo    Color Picker 编译脚本
echo ====================================
echo.

cd /d "%~dp0"

REM 设置 VS2022 Professional 环境
call "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat"

if errorlevel 1 (
    echo [错误] 无法加载 Visual Studio 环境
    pause
    exit /b 1
)

echo.
echo [1/2] 正在编译...
echo.

cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib

if errorlevel 1 (
    echo.
    echo [错误] 编译失败！
    pause
    exit /b 1
)

echo.
echo [2/2] 清理临时文件...
del *.obj >nul 2>&1

echo.
echo ====================================
echo   编译成功！
echo ====================================
echo.
dir ColorPicker.exe | find "ColorPicker.exe"
echo.
echo 按任意键运行程序...
pause >nul

start ColorPicker.exe
