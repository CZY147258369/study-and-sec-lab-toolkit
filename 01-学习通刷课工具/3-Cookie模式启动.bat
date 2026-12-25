@echo off
chcp 65001 >nul
cd /d "%~dp0"
title 超星学习通刷课工具 - Cookie 模式启动
echo ====================================================
echo   超星学习通自动刷课工具（使用 cookies.txt 登录）
echo   请确保已将浏览器复制的 Cookie 粘贴保存到 cookies.txt
echo ====================================================
echo.
if not exist "chaoxing.exe" (
    echo [错误] 未找到 chaoxing.exe！请确认已完整解压压缩包，且未被杀毒软件误删。
    pause
    exit /b 1
)
chaoxing.exe --use-cookies
echo.
echo 程序已结束，按任意键关闭窗口...
pause >nul
