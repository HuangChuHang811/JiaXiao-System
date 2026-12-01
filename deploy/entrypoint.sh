#!/bin/sh
# 容器启动时根据环境变量生成 jdbc.properties，避免把数据库密码写死在 WAR 中
set -eu

DB_HOST="${DB_HOST:-db}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-jiaxiao}"
DB_USER="${DB_USER:-jiaxiao}"
DB_PASSWORD="${DB_PASSWORD:-Jx@2026}"

CONF_DIR="/usr/local/tomcat/webapps/JiaXiao/WEB-INF/classes"
mkdir -p "$CONF_DIR"

cat > "$CONF_DIR/jdbc.properties" <<EOF
jdbc.driver=com.mysql.cj.jdbc.Driver
jdbc.url=jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}?useSSL=false&useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
jdbc.username=${DB_USER}
jdbc.password=${DB_PASSWORD}
EOF

echo "[entrypoint] jdbc.url=jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}"
exec catalina.sh run
