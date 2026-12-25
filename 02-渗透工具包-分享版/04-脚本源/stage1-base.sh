#!/usr/bin/env bash
# Stage 1: Kali 镜像源 + apt 更新 + 检查工具可用性
set -u
export DEBIAN_FRONTEND=noninteractive

echo "=== 换清华源 ==="
sed -i 's|http://http.kali.org/kali/|https://mirrors.tuna.tsinghua.edu.cn/kali/|' /etc/apt/sources.list.d/*.sources
grep -h "URIs" /etc/apt/sources.list.d/*.sources

echo "=== apt update ==="
apt-get update -qq 2>&1 | tail -5

echo "=== 可用性检查 ==="
for p in nmap sqlmap commix nikto wpscan whatweb zaproxy metasploit-framework \
         gobuster feroxbuster ffuf dirsearch seclists nuclei subfinder amass \
         httpx-toolkit naabu katana dalfox arjun xsstrike ssrfmap ysoserial ghidra \
         nodejs npm pipx python3-venv git jq curl unzip openjdk-21-jre-headless; do
  v=$(apt-cache policy "$p" 2>/dev/null | awk '/Candidate:/{print $2}')
  printf "%-28s %s\n" "$p" "${v:-NOT-FOUND}"
done
echo "=== STAGE1 DONE ==="
