@echo off
chcp 65001 >nul
setlocal
if exist "%~dp0tools\build.ps1" goto :run
echo.
echo  ☆====================================================☆
echo   [LR-警报] 嘀…补给舱扫描不到 tools\build.ps1 啦！
echo   请先把整个压缩包解压到一个固定文件夹，再双击启动 LR 哦～
echo  ☆====================================================☆
echo.
pause
exit /b 1

:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\build.ps1" %*
exit /b %errorlevel%
