@echo off
echo ====================================
echo    Color Picker - Build and Run
echo ====================================
echo.

REM Find Visual Studio 2019
set VS_BAT=C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat

if not exist "%VS_BAT%" (
    set VS_BAT=C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat
)

if not exist "%VS_BAT%" (
    set VS_BAT=C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat
)

if not exist "%VS_BAT%" (
    set VS_BAT=C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat
)

if not exist "%VS_BAT%" (
    echo [ERROR] Visual Studio not found!
    echo Please install Visual Studio 2019 or 2022
    echo.
    pause
    exit /b 1
)

echo [INFO] Setting up build environment...
call "%VS_BAT%" >nul 2>&1

echo [INFO] Compiling...
echo.

cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib

if errorlevel 1 (
    echo.
    echo [ERROR] Compilation failed!
    pause
    exit /b 1
)

echo.
echo [INFO] Cleaning up...
del *.obj >nul 2>&1

echo.
echo ====================================
echo   Build SUCCESS!
echo ====================================
echo.

dir ColorPicker.exe | find "ColorPicker.exe"

echo.
echo Press any key to run the program...
pause >nul

start ColorPicker.exe
