#!/usr/bin/env bash
set -u
echo "=== docker 启动 ==="
systemctl enable --now docker 2>&1 | tail -2
sleep 5
systemctl is-active docker
/usr/bin/docker version --format 'server {{.Server.Version}}' 2>&1 | head -2

echo
echo "=== 镜像源 + 拉镜像 ==="
mkdir -p /etc/docker
cat > /etc/docker/daemon.json <<'EOF'
{ "registry-mirrors": ["https://docker.m.daocloud.io", "https://dockerproxy.net"] }
EOF
systemctl restart docker
sleep 5
/usr/bin/docker info 2>/dev/null | grep -A3 "Registry Mirrors" | head -5

for img in bkimminich/juice-shop:latest vulnerables/web-dvwa:latest webgoat/webgoat:latest; do
  echo "--- pull $img"
  timeout 420 /usr/bin/docker pull "$img" 2>&1 | tail -3
done
echo "=== 本地镜像 ==="
/usr/bin/docker images --format '{{.Repository}}:{{.Tag}}  {{.Size}}' 2>&1 | head -6
