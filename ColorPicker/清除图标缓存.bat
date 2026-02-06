@echo off
echo ====================================
echo    清除 Windows 图标缓存
echo ====================================
echo.

echo [1/3] 停止 Windows 资源管理器...
taskkill /f /im explorer.exe

echo [2/3] 删除图标缓存文件...
del /f /s /q "%USERPROFILE%\AppData\Local\IconCache.db"
del /f /s /q "%USERPROFILE%\AppData\Local\Microsoft\Windows\Explorer\iconcache*"
del /f /s /q "%USERPROFILE%\AppData\Local\Microsoft\Windows\Explorer\*.db"

echo [3/3] 重新启动资源管理器...
start explorer.exe

echo.
echo ====================================
echo   图标缓存已清除！
echo ====================================
echo.
echo 请查看文件夹小图标是否已更新
echo.
pause
