#!/usr/bin/env bash
# 上机考试管理系统 Linux 部署脚本（Tomcat 9）
# 用法: sudo TOMCAT_HOME=/opt/tomcat9 TOMCAT_USER=tomcat DATA_DIR=/opt/examdata ./linux-deploy.sh
set -euo pipefail

TOMCAT_HOME="${1:-${TOMCAT_HOME:-/opt/tomcat9}}"
BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="exam"
SRC_APP="$BASE_DIR/exam"
DATA_DIR="${DATA_DIR:-/opt/examdata}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-exam}"
DB_USER="${DB_USER:-exam}"
DB_PASS="${DB_PASS:-123456}"
TOMCAT_USER="${TOMCAT_USER:-tomcat}"
INIT_DB="${INIT_DB:-0}"

if [ "$(id -u)" -ne 0 ]; then
  echo "请使用 root 或 sudo 运行本脚本"; exit 1
fi
if [ ! -d "$SRC_APP" ]; then
  echo "错误：缺失 $SRC_APP"; exit 1
fi
if [ ! -d "$TOMCAT_HOME/webapps" ]; then
  echo "错误：TOMCAT_HOME 不正确：$TOMCAT_HOME"; exit 1
fi

SERVICE=""
for s in tomcat9 tomcat; do
  if systemctl list-unit-files 2>/dev/null | grep -q "^${s}\.service"; then SERVICE="$s"; break; fi
done

stop_tomcat() {
  echo ">> 停止 Tomcat"
  if [ -n "$SERVICE" ]; then
    systemctl stop "$SERVICE" || true
  elif [ -x "$TOMCAT_HOME/bin/shutdown.sh" ]; then
    "$TOMCAT_HOME/bin/shutdown.sh" || true
  fi
  sleep 3
}
start_tomcat() {
  echo ">> 启动 Tomcat"
  if [ -n "$SERVICE" ]; then
    systemctl start "$SERVICE"
  else
    "$TOMCAT_HOME/bin/startup.sh"
  fi
}

if [ "$INIT_DB" = "1" ]; then
  echo "!! INIT_DB=1：将执行 sql/init-db.sql（会删除并重建 exam 库中的表）"
  read -r -p "确认继续? [y/N] " ans
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    mysql --host="$DB_HOST" --port="$DB_PORT" --user="$DB_USER" --password="$DB_PASS" \
      --default-character-set=utf8mb4 < "$BASE_DIR/sql/init-db.sql"
  else
    echo "已跳过建库"
  fi
else
  echo ">> 跳过建库（如需初始化：INIT_DB=1 $0）"
fi

stop_tomcat

if [ -d "$TOMCAT_HOME/webapps/$APP_NAME" ]; then
  BAK="$TOMCAT_HOME/webapps/${APP_NAME}.bak_$(date +%Y%m%d_%H%M%S)"
  echo ">> 备份旧应用到 $BAK"
  mv "$TOMCAT_HOME/webapps/$APP_NAME" "$BAK"
fi

echo ">> 复制应用"
cp -r "$SRC_APP" "$TOMCAT_HOME/webapps/$APP_NAME"

APP_PROPS="$TOMCAT_HOME/webapps/$APP_NAME/WEB-INF/classes/app.properties"
cat > "$APP_PROPS" <<EOF
# 由 linux-deploy.sh 生成
jdbc.driver=com.mysql.cj.jdbc.Driver
jdbc.url=jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}?useUnicode=true&characterEncoding=UTF-8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai&connectionCollation=utf8mb4_general_ci
jdbc.username=${DB_USER}
jdbc.password=${DB_PASS}
data.dir=${DATA_DIR}
EOF

echo ">> 准备数据目录 $DATA_DIR"
mkdir -p "$DATA_DIR"
if id "$TOMCAT_USER" >/dev/null 2>&1; then
  chown -R "$TOMCAT_USER":"$TOMCAT_USER" "$DATA_DIR"
  chown -R "$TOMCAT_USER":"$TOMCAT_USER" "$TOMCAT_HOME/webapps/$APP_NAME"
fi

echo ">> 清理 JSP 缓存"
rm -rf "$TOMCAT_HOME/work/Catalina/localhost/$APP_NAME"

JAVA_BIN="${JAVA_HOME:+$JAVA_HOME/bin/java}"
JAVA_BIN="${JAVA_BIN:-java}"
JVER="$("$JAVA_BIN" -version 2>&1 | awk -F'"' '/version/ {print $2}' | awk -F. '{print $1}')"
SETENV="$TOMCAT_HOME/bin/setenv.sh"
touch "$SETENV"
if ! grep -q "file.encoding" "$SETENV"; then
  echo 'export CATALINA_OPTS="$CATALINA_OPTS -Dfile.encoding=UTF-8"' >> "$SETENV"
fi
if [ "${JVER:-0}" -ge 9 ] 2>/dev/null; then
  if ! grep -q "add-opens" "$SETENV"; then
    cat >> "$SETENV" <<'EOF2'
export CATALINA_OPTS="$CATALINA_OPTS --add-opens=java.base/java.lang=ALL-UNNAMED --add-opens=java.base/java.lang.invoke=ALL-UNNAMED --add-opens=java.base/java.lang.reflect=ALL-UNNAMED --add-opens=java.base/java.io=ALL-UNNAMED --add-opens=java.base/java.util=ALL-UNNAMED --add-opens=java.base/java.util.concurrent=ALL-UNNAMED --add-opens=java.rmi/sun.rmi.transport=ALL-UNNAMED"
EOF2
  fi
fi

start_tomcat
sleep 15
if curl -fsS "http://127.0.0.1:8080/${APP_NAME}/login" >/dev/null 2>&1; then
  echo ">> 部署成功：http://服务器IP:8080/${APP_NAME}/"
  echo "   管理员 admin/admin123 ；教师 t001/123456"
else
  echo "!! 检查失败，请查看 $TOMCAT_HOME/logs/catalina.out"
fi
