#!/usr/bin/env bash
# ============================================================
#  渗透工具栈 一键安装脚本（WSL2 / Debian / Ubuntu / Kali 通用）
#  用法：  bash 01-一键安装.sh            # 装核心工具 + 靶场
#          bash 01-一键安装.sh --with-rea  # 额外装 REA 逆向引擎
#  需要：  root 或 sudo；能访问 apt 源；磁盘 ~8 GB
# ============================================================
set -u
SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO="sudo"
WITH_REA=0
[ "${1:-}" = "--with-rea" ] && WITH_REA=1

log(){ printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
die(){ printf '\n\033[1;31m[X] %s\033[0m\n' "$*"; exit 1; }

log "1/8 更新软件源"
$SUDO apt-get update -qq || die "apt update 失败，检查网络或换源"

log "2/8 侦察 / 漏扫 / 注入 / 爆破 / 爬虫"
$SUDO apt-get install -y --no-install-recommends \
  nmap sqlmap nikto whatweb wpscan \
  ffuf gobuster feroxbuster dirsearch \
  commix seclists curl wget git python3 python3-pip python3-venv \
  jq unzip zip ruby perl libxml-writer-perl \
  dirb dnsutils netcat-traditional \
  2>&1 | tail -5

log "3/8 ProjectDiscovery 系（nuclei / subfinder / httpx / naabu / katana / amass / gau）"
for p in nuclei subfinder naabu katana; do
  $SUDO apt-get install -y "$p" 2>/dev/null || echo "  (apt 无 $p，稍后可手动装)"
done
# httpx 命令名可能是 httpx-toolkit（避免和 python httpx 冲突）
$SUDO apt-get install -y httpx-toolkit 2>/dev/null || $SUDO apt-get install -y httpx 2>/dev/null || true
$SUDO apt-get install -y amass gau 2>/dev/null || true

log "4/8 XSS / SSRF / 反序列化 / 利用框架"
$SUDO apt-get install -y xsstrike commix 2>/dev/null || true
$SUDO apt-get install -y metasploit-framework 2>/dev/null || echo "  (metasploit 需 Kali 源，跳过)"
$SUDO apt-get install -y ghauri 2>/dev/null || true
if command -v msfdb >/dev/null 2>&1; then
  $SUDO systemctl enable --now postgresql 2>/dev/null || true
  $SUDO msfdb init 2>/dev/null || true
fi

log "5/8 nuclei 模板（GitHub 不通时走 gh-proxy 镜像）"
mkdir -p "$HOME"
if [ ! -d "$HOME/nuclei-templates" ]; then
  ( curl -fL --max-time 600 -o /tmp/nt.zip \
      https://github.com/projectdiscovery/nuclei-templates/archive/refs/heads/main.zip \
    || curl -fL --max-time 600 -o /tmp/nt.zip \
      https://gh-proxy.com/https://github.com/projectdiscovery/nuclei-templates/archive/refs/heads/main.zip ) \
    && unzip -q -o /tmp/nt.zip -d /tmp/nt \
    && rm -rf "$HOME/nuclei-templates" \
    && mv /tmp/nt/nuclei-templates-main "$HOME/nuclei-templates" \
    && echo "  模板数: $(find "$HOME/nuclei-templates" -name '*.yaml' | wc -l)"
fi

log "6/8 爬虫栈（venv 隔离，不污染系统 python）"
python3 -m venv "$HOME/.sectools-venv" 2>/dev/null || true
VP="$HOME/.sectools-venv/bin/pip"
[ -x "$VP" ] || VP="pip3"
$VP install -q -i https://pypi.tuna.tsinghua.edu.cn/simple \
  requests beautifulsoup4 lxml scrapy trafilatura curl_cffi selenium playwright 2>&1 | tail -3
"$HOME/.sectools-venv/bin/playwright" install chromium 2>/dev/null \
  || PLAYWRIGHT_DOWNLOAD_HOST=https://cdn.npmmirror.com/binaries/playwright \
     "$HOME/.sectools-venv/bin/playwright" install chromium 2>/dev/null || true

log "7/8 Docker 靶场（Juice Shop / DVWA / WebGoat）"
if ! command -v docker >/dev/null 2>&1; then
  $SUDO apt-get install -y docker.io 2>/dev/null || true
  $SUDO systemctl enable --now docker 2>/dev/null || $SUDO service docker start 2>/dev/null || true
fi
if command -v docker >/dev/null 2>&1; then
  $SUDO mkdir -p /etc/docker
  [ -f /etc/docker/daemon.json ] || echo '{"registry-mirrors":["https://docker.m.daocloud.io","https://dockerproxy.net"]}' | $SUDO tee /etc/docker/daemon.json >/dev/null
  $SUDO systemctl restart docker 2>/dev/null || true
  $SUDO docker run -d --name juice   -p 127.0.0.1:3000:3000 --restart unless-stopped bkimminich/juice-shop:latest || true
  $SUDO docker run -d --name dvwa    -p 127.0.0.1:8081:80   --restart unless-stopped vulnerables/web-dvwa:latest || true
  $SUDO docker run -d --name webgoat -p 127.0.0.1:8082:8080 --restart unless-stopped webgoat/webgoat:latest || true
fi
# vulhub（几百个真实 CVE 环境）
[ -d "$HOME/vulhub" ] || git clone --depth 1 https://github.com/vulhub/vulhub.git "$HOME/vulhub" 2>/dev/null \
  || git clone --depth 1 https://gh-proxy.com/https://github.com/vulhub/vulhub.git "$HOME/vulhub" 2>/dev/null || true

if [ "$WITH_REA" = "1" ]; then
  log "8/8 REA 逆向引擎（需 Node 22.23+ / 24.22+）"
  if command -v npm >/dev/null 2>&1; then
    mkdir -p "$HOME/rea" && ( cd "$HOME/rea" && npm i -g rea-agents@6.8.0 --prefix "$HOME/rea/npm-global" --ignore-scripts 2>&1 | tail -3 )
    echo "  加 PATH: export PATH=\$HOME/rea/npm-global/bin:\$PATH"
    echo "  Ghidra 深度反编译需另装 Ghidra 12.1.x + JDK21，并设 GHIDRA_INSTALL_DIR"
  else
    echo "  未找到 npm，跳过 REA"
  fi
else
  log "8/8 跳过 REA（要装加参数 --with-rea）"
fi

log "完成。自检："
for c in nmap sqlmap nuclei ffuf gobuster feroxbuster dirsearch commix xsstrike dalfox whatweb nikto; do
  printf '  %-12s %s\n' "$c" "$(command -v $c || echo 未安装)"
done
echo
echo "  靶场: 127.0.0.1:3000 (Juice Shop) / 8081 (DVWA, admin:password) / 8082 (WebGoat /WebGoat/login)"
echo "  注意: 只能在靶场、自己的资产或有书面授权的目标上使用。"
