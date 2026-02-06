@echo off
echo Setting up Visual Studio environment...
call "C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat"

echo.
echo Compiling...
cd /d "%~dp0"

cl.exe /O2 /MT /EHsc /D"UNICODE" /D"_UNICODE" ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib

if errorlevel 1 (
    echo.
    echo Compile failed!
    pause
    exit /b 1
)

echo.
echo Cleaning up...
del *.obj >nul 2>&1

echo.
echo ====================================
echo Build successful!
echo Output: ColorPicker.exe
echo ====================================
dir ColorPicker.exe
echo.
pause
