@echo off
echo ====================================
echo  Color Picker - Build with Icon
echo ====================================
echo.

REM Find Visual Studio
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
    pause
    exit /b 1
)

echo [INFO] Setting up build environment...
call "%VS_BAT%" >nul 2>&1

echo [INFO] Checking for 111.ico...
if not exist "111.ico" (
    echo.
    echo [WARNING] 111.ico not found!
    echo.
    echo To create 111.ico, run one of these:
    echo   1. create_icon.bat  ^(requires Python^)
    echo   2. Use online tool: https://cloudconvert.com/svg-to-ico
    echo.
    echo Press any key to continue without custom icon...
    pause >nul
)

echo.
echo [INFO] Compiling...

if exist "111.ico" (
    REM Compile with icon resource
    rc.exe resource.rc 2>nul
    if errorlevel 1 (
        echo [WARNING] Resource compiler failed, building without icon...
        cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib
    ) else (
        cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp resource.res /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib
        del resource.res >nul 2>&1
    )
) else (
    REM Compile without icon
    cl.exe /O2 /MT /EHsc /DUNICODE /D_UNICODE ColorPicker.cpp /Fe:ColorPicker.exe /link /SUBSYSTEM:WINDOWS user32.lib gdi32.lib
)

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
