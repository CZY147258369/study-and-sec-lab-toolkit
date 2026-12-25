#!/usr/bin/env bash
# Stage 3: 补 kali 仓库里没有的东西（python 库 / ssrfmap / ysoserial / go 小工具 / playwright）
set -u
export DEBIAN_FRONTEND=noninteractive
mkdir -p /opt/sectools && cd /opt/sectools

echo "=== python 虚拟环境 ==="
python3 -m venv /opt/sectools/venv
VP=/opt/sectools/venv/bin
$VP/pip install -q --upgrade pip -i https://pypi.tuna.tsinghua.edu.cn/simple

echo "=== python 库（爬虫/利用类） ==="
$VP/pip install -i https://pypi.tuna.tsinghua.edu.cn/simple \
  requests beautifulsoup4 lxml scrapy trafilatura curl_cffi markdown \
  playwright selenium undetected-chromedriver 2>&1 | tail -4
$VP/python -c "import requests,bs4,scrapy,trafilatura,curl_cffi;print('libs OK')" 2>&1 | tail -2

echo "=== playwright chromium ==="
export PLAYWRIGHT_DOWNLOAD_HOST=https://cdn.npmmirror.com/binaries/playwright
$VP/python -m playwright install chromium 2>&1 | tail -3
$VP/python -m playwright install-deps chromium 2>&1 | tail -3

echo "=== SSRFmap ==="
[ -d SSRFmap ] || git clone --depth 1 https://github.com/swisskyrepo/SSRFmap.git
$VP/pip install -q -i https://pypi.tuna.tsinghua.edu.cn/simple requests 2>&1 | tail -1

echo "=== ysoserial ==="
mkdir -p ysoserial && (cd ysoserial && [ -f ysoserial-all.jar ] || \
  curl -sL --retry 3 -o ysoserial-all.jar https://github.com/frohoff/ysoserial/releases/download/v0.0.6/ysoserial-all.jar; ls -lh ysoserial-all.jar)

echo "=== ghauri / XSStrike(apt已装) 补充 ==="
$VP/pip install -q -i https://pypi.tuna.tsinghua.edu.cn/simple ghauri 2>&1 | tail -2

echo "=== go 小工具（gau / waybackurls） ==="
export GOPROXY=https://goproxy.cn,direct
export GOPATH=/opt/sectools/go GOBIN=/usr/local/bin
go install github.com/lc/gau/v2/cmd/gau@latest 2>&1 | tail -2
go install github.com/tomnomnom/waybackurls@latest 2>&1 | tail -2
command -v gau waybackurls

echo "=== 版本汇总 ==="
$VP/pip list 2>/dev/null | grep -iE "scrapy|trafilatura|curl|playwright|selenium|ghauri" | head
echo "=== STAGE3 DONE ==="
