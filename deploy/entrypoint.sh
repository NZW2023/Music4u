#!/bin/bash
set -euo pipefail

xml_escape() {
  printf '%s' "$1" | sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/"/\&quot;/g' \
    -e "s/'/\&apos;/g"
}

DB_HOST_WAS_SET="${DB_HOST:+1}"
DB_HOST="${DB_HOST:-localhost}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-music4udb}"
DB_USER="${DB_USER:-root}"
DB_PASSWORD="${DB_PASSWORD:-1234}"

# Railway (and many MySQL providers) expose a mysql:// URL. Use its parts
# when explicit DB_* variables were not supplied.
RAW_MYSQL_URL="${MYSQL_URL:-${DATABASE_URL:-}}"
if [ -z "${DB_URL:-}" ] && [ -z "$DB_HOST_WAS_SET" ] && [ -n "$RAW_MYSQL_URL" ]; then
  case "$RAW_MYSQL_URL" in
    mysql://*|mysql2://*)
      url_rest="${RAW_MYSQL_URL#*://}"
      credentials="${url_rest%%@*}"
      host_and_db="${url_rest#*@}"
      parsed_user="$(printf '%s' "${credentials%%:*}" | sed 's/%40/@/g; s/%3A/:/g')"
      parsed_pass="$(printf '%s' "${credentials#*:}" | sed 's/%40/@/g; s/%3A/:/g')"
      host_port="${host_and_db%%/*}"
      parsed_db="${host_and_db#*/}"
      parsed_db="${parsed_db%%\?*}"
      DB_USER="$parsed_user"
      DB_PASSWORD="$parsed_pass"
      DB_HOST="${host_port%%:*}"
      DB_PORT="${host_port##*:}"
      if [ "$DB_PORT" = "$DB_HOST" ]; then DB_PORT="3306"; fi
      DB_NAME="$parsed_db"
      ;;
  esac
fi

if [ -n "${DB_URL:-}" ]; then
  JDBC_URL="$DB_URL"
else
  JDBC_URL="jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8"
fi

CATALINA_BASE="${CATALINA_BASE:-${CATALINA_HOME:-/usr/local/tomcat}}"
UPLOAD_DIR="${UPLOAD_DIR:-/data/uploads}"
mkdir -p "$UPLOAD_DIR/song/songFiles" "$UPLOAD_DIR/album/album_img" \
  "$UPLOAD_DIR/artist/artistImg" "$UPLOAD_DIR/user/profile-images"

CATALINA_BASE="${CATALINA_BASE:-$CATALINA_HOME}"
mkdir -p "$CATALINA_BASE/conf/Catalina/localhost"
cat > "$CATALINA_BASE/conf/Catalina/localhost/ROOT.xml" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<Context>
  <Resource name="jdbc/music4u_site" auth="Container" type="javax.sql.DataSource"
    maxTotal="20" maxIdle="10" minIdle="2" maxWaitMillis="10000"
    validationQuery="SELECT 1" testOnBorrow="true"
    username="$(xml_escape "$DB_USER")" password="$(xml_escape "$DB_PASSWORD")"
    driverClassName="com.mysql.cj.jdbc.Driver"
    url="$(xml_escape "$JDBC_URL")" />
  <Resources>
    <PreResources className="org.apache.catalina.webresources.DirResourceSet"
      base="$(xml_escape "$UPLOAD_DIR")" webAppMount="/template" />
  </Resources>
</Context>
EOF

echo "Music4u starting with database ${DB_HOST}:${DB_PORT}/${DB_NAME} and uploads at ${UPLOAD_DIR}"
exec "$@"
