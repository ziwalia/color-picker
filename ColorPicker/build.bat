@echo off
echo ====================================
echo    桌面取色器 - 编译脚本
echo ====================================
echo.

REM 查找 Visual Studio 编译器
call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" 2>nul
if errorlevel 1 (
    call "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat" 2>nul
)
if errorlevel 1 (
    call "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat" 2>nul
)
if errorlevel 1 (
    call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" 2>nul
)
if errorlevel 1 (
    call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Professional\VC\Auxiliary\Build\vcvars64.bat" 2>nul
)
if errorlevel 1 (
    call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Enterprise\VC\Auxiliary\Build\vcvars64.bat" 2>nul
)

if errorlevel 1 (
    echo [错误] 未找到 Visual Studio 编译器！
    echo 请安装 Visual Studio 2019 或 2022
    pause
    exit /b 1
)

echo.
echo [1/3] 正在编译...
echo.

REM 编译选项
set CL_FLAGS=/O2 /MT /EHsc /D"UNICODE" /D"_UNICODE" /nologo /W3
set LINK_FLAGS=/SUBSYSTEM:WINDOWS /user32.lib /gdi32.lib /nologo

cl.exe %CL_FLAGS% ColorPicker.cpp /Fe:ColorPicker.exe /link %LINK_FLAGS%

if errorlevel 1 (
    echo.
    echo [错误] 编译失败！
    pause
    exit /b 1
)

echo.
echo [2/3] 清理临时文件...
del *.obj >nul 2>&1

echo.
echo [3/3] 编译完成！
echo.
echo ====================================
echo   输出文件: ColorPicker.exe
echo   文件大小:
dir ColorPicker.exe | find "ColorPicker.exe"
echo ====================================
echo.
echo 按任意键运行程序...
pause >nul

start ColorPicker.exe
