#!/usr/bin/env bash
set -e

SERVICE_NAME='microsocks'
INSTALL_DIR='/usr/local/microsocks'
LISTEN_IP='0.0.0.0'

if [ "$(id -u)" -ne 0 ]; then
  echo '请用 root 运行'
  exit 1
fi

rand_port() {
  while true; do
    port=$(shuf -i 10000-65535 -n 1)
    if ! ss -lnt | awk '{print $4}' | grep -q ":${port}$"; then
      echo "$port"
      return
    fi
  done
}

rand_user() {
  if command -v openssl >/dev/null 2>&1; then
    echo "user_$(openssl rand -hex 4)"
  else
    echo "user_$(head /dev/urandom | tr -dc 'a-z0-9' | head -c 8)"
  fi
}

rand_pass() {
  if command -v uuidgen >/dev/null 2>&1; then
    uuidgen
  elif [ -f /proc/sys/kernel/random/uuid ]; then
    cat /proc/sys/kernel/random/uuid
  else
    python3 -c 'import uuid; print(uuid.uuid4())'
  fi
}

SOCKS_PORT=$(rand_port)
SOCKS_USER=$(rand_user)
SOCKS_PASS=$(rand_pass)

echo '>>> 安装依赖'
apt update
apt install -y git build-essential uuid-runtime curl

echo '>>> 下载 MicroSocks'
rm -rf /tmp/microsocks
git clone https://github.com/rofl0r/microsocks.git /tmp/microsocks

echo '>>> 编译安装'
mkdir -p "$INSTALL_DIR"
cd /tmp/microsocks
make
install -m 755 microsocks "$INSTALL_DIR/microsocks"

echo '>>> 创建 systemd 服务'
cat > /etc/systemd/system/${SERVICE_NAME}.service <<EOF
[Unit]
Description=MicroSocks SOCKS5 Server
After=network.target

[Service]
Type=simple
ExecStart=${INSTALL_DIR}/microsocks -i ${LISTEN_IP} -p ${SOCKS_PORT} -u ${SOCKS_USER} -P ${SOCKS_PASS}
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable ${SERVICE_NAME}
systemctl restart ${SERVICE_NAME}

SERVER_IP=$(curl -4 -s ifconfig.me || true)
if [ -z "$SERVER_IP" ]; then
  SERVER_IP='请手动查看服务器公网 IP'
fi

echo
echo '========================================'
echo 'SOCKS5 已安装完成'
echo '========================================'
echo "地址: ${SERVER_IP}"
echo "端口: ${SOCKS_PORT}"
echo "用户名: ${SOCKS_USER}"
echo "密码: ${SOCKS_PASS}"
echo '========================================'
echo
echo "查看状态: systemctl status ${SERVICE_NAME}"
echo "查看日志: journalctl -u ${SERVICE_NAME} -f"
