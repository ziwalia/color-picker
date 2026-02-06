@echo off
echo ====================================
echo    桌面取色器 - MinGW编译脚本
echo ====================================
echo.

REM 检查 g++.exe 是否存在
where g++.exe >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到 MinGW 编译器！
    echo 请将 MinGW\bin 目录添加到 PATH 环境变量
    echo 或使用 build.bat (需要 Visual Studio)
    echo.
    pause
    exit /b 1
)

echo [1/3] 正在编译...
echo.

g++ -o ColorPicker.exe ColorPicker.cpp -mwindows -static-libgcc -static-libstdc++ -s -O2

if errorlevel 1 (
    echo.
    echo [错误] 编译失败！
    pause
    exit /b 1
)

echo.
echo [2/3] 编译完成！
echo.
echo [3/3] 文件信息:
dir ColorPicker.exe | find "ColorPicker.exe"
echo ====================================
echo.
echo 按任意键运行程序...
pause >nul

start ColorPicker.exe
