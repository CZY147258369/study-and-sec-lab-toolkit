@echo off
chcp 936 >nul
title 自带小靶场 127.0.0.1:8099
echo   单文件靶场: SQL注入 / XSS / 路径穿越 / .git 泄露 / 备份文件 / 未授权 admin
echo   地址: http://127.0.0.1:8099   （只监听本机）
echo   这个窗口别关，关掉等于停止靶场
echo ============================================================
wsl.exe -d kali-linux --cd "%~dp0" -- bash ./start-lab.sh
pause
