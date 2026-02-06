@echo off
echo ====================================
echo   彻底清除 Windows 图标缓存
echo ====================================
echo.

echo [警告] 此操作将关闭所有资源管理器窗口
echo 请保存正在工作的文件
echo.
pause

echo.
echo [1/5] 关闭资源管理器...
taskkill /f /im explorer.exe

timeout /t 2 /nobreak >nul

echo [2/5] 删除主图标缓存...
del /f /s /q "%LOCALAPPDATA%\IconCache.db" 2>nul

echo [3/5] 删除资源管理器图标缓存...
del /f /s /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache*" 2>nul
del /f /s /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\*.db" 2>nul

echo [4/5] 删除缩略图缓存...
del /f /s /q "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache*" 2>nul

echo [5/5] 重新启动资源管理器...
start explorer.exe

echo.
echo ====================================
echo   缓存清除完成！
echo ====================================
echo.
echo 如果图标仍未更新，请尝试：
echo 1. 重启计算机
echo 2. 或修改 ColorPicker.exe 文件名
echo.
pause
