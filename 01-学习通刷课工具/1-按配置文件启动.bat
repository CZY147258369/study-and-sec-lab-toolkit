@echo off
chcp 65001 >nul
cd /d "%~dp0"
title 超星学习通刷课工具 - 按配置文件启动
echo ====================================================
echo   超星学习通自动刷课工具（读取 config.ini 启动）
echo   如首次使用，请先双击「4-打开配置文件.bat」填写账号密码
echo ====================================================
echo.
if not exist "chaoxing.exe" (
    echo [错误] 未找到 chaoxing.exe！请确认已完整解压压缩包，且未被杀毒软件误删。
    pause
    exit /b 1
)
chaoxing.exe -c config.ini
echo.
echo 程序已结束，按任意键关闭窗口...
pause >nul
