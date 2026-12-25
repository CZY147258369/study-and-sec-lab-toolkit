#!/usr/bin/env bash
# Stage 2: 一次性装齐 apt 里的全部工具
set -u
export DEBIAN_FRONTEND=noninteractive

PKGS="nmap sqlmap commix nikto wpscan whatweb zaproxy metasploit-framework \
gobuster feroxbuster ffuf dirsearch seclists nuclei subfinder amass httpx-toolkit \
naabu katana dalfox arjun xsstrike ghidra pipx python3-venv python3-pip python3-dev \
git jq curl unzip openjdk-21-jre-headless nodejs npm golang-go build-essential ca-certificates"

echo "=== apt install 开始 $(date +%H:%M:%S) ==="
apt-get install -y $PKGS 2>&1 | grep -E "^(正在|Get:|Need to get|After this|Setting up|E:)" | tail -40
echo "=== apt install 结束 $(date +%H:%M:%S) rc=$? ==="

echo "=== 版本速查 ==="
for c in nmap sqlmap commix nikto wpscan whatweb ffuf gobuster feroxbuster nuclei \
         subfinder amass naabu katana dalfox arjun xsstrike msfconsole ghidraRun java node npm go; do
  printf "%-14s " "$c"
  command -v "$c" >/dev/null 2>&1 && echo "OK $(command -v $c)" || echo "MISSING"
done
ls /usr/share/seclists >/dev/null 2>&1 && echo "seclists: $(du -sh /usr/share/seclists | cut -f1)" || echo "seclists: MISSING"
echo "=== STAGE2 DONE ==="
