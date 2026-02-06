@echo off
echo 正在编译 ColorPicker...
cd /d "%~dp0"

REM 尝试查找 VS2022
if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
) else if exist "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat"
) else if exist "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat" (
    call "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat"
) else (
    echo 未找到 Visual Studio 2022，尝试 VS2019...
    if exist "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" (
        call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat"
    )
)

echo.
echo 开始编译...
cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib

if errorlevel 1 (
    echo.
    echo 编译失败！
    pause
    exit /b 1
)

echo.
echo 清理临时文件...
del *.obj >nul 2>&1

echo.
echo ====================================
echo 编译成功！
echo 输出文件: ColorPicker.exe
echo ====================================
dir ColorPicker.exe | find "ColorPicker.exe"
echo.
echo 按任意键运行程序...
pause >nul

start ColorPicker.exe
