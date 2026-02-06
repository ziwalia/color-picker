@echo off
echo ====================================
echo   Creating Icon for Color Picker
echo ====================================
echo.

REM Check if Python is available
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python not found!
    echo.
    echo Option 1: Install Python from https://python.org
    echo Option 2: Use online tool to convert icon.svg to 111.ico
    echo           - Visit: https://cloudconvert.com/svg-to-ico
    echo           - Upload icon.svg
    echo           - Download as 111.ico
    echo           - Place in ColorPicker folder
    echo.
    pause
    exit /b 1
)

echo [INFO] Installing required packages...
pip install Pillow -q

echo.
echo [INFO] Generating icon files...
python generate_icon.py

if exist 111.ico (
    echo.
    echo ====================================
    echo   SUCCESS! Icon created: 111.ico
    echo ====================================
    echo.
    echo Now run: build_with_icon.bat
) else (
    echo.
    echo [ERROR] Failed to create 111.ico
    echo Please use online tool instead:
    echo https://cloudconvert.com/svg-to-ico
)

pause
