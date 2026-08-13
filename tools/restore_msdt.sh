#!/usr/bin/env bash
# 把 msdt/ 下的 MyISAM 物理文件挂载进一个临时 MariaDB 实例，然后导出成文本。
#
# 背景：msdt/ 是从 MySQL 5.x 的 mysql 系统库直接拷出来的 .frm/.MYD/.MYI。
# MySQL 8 已经不认 .frm，所以这里用 MariaDB 10.11（仍支持 .frm）来读。
# 这些文件被当作一个普通库 msdt 挂载，而不是覆盖服务器自己的 mysql 库——
# 后者的表结构和当前版本不一致，直接覆盖会起不来。
#
# 用法: tools/restore_msdt.sh [源目录] [工作目录]

set -euo pipefail

SRC="${1:-msdt}"
WORK="${2:-/tmp/msdt-restore}"
SOCK=/tmp/msdt.sock          # unix socket 路径上限 107 字符，别放太深
PIDFILE=/tmp/msdt.pid
OUT=dump

command -v mariadbd >/dev/null || { echo "缺少 mariadb-server，请先安装"; exit 1; }
[ -f "$SRC/proc.frm" ] || { echo "在 $SRC 下找不到 proc.frm"; exit 1; }

echo "==> 初始化数据目录 $WORK/datadir"
rm -rf "$WORK"
mkdir -p "$WORK/datadir"
mariadb-install-db --user=root --datadir="$WORK/datadir" \
  --auth-root-authentication-method=socket > "$WORK/install.log" 2>&1

echo "==> 拷贝 $SRC/* 到 datadir，作为库 msdt"
mkdir -p "$WORK/datadir/msdt"
cp "$SRC"/* "$WORK/datadir/msdt/"

echo "==> 启动实例"
# skip-grant-tables: 这些文件里的权限表和当前版本不兼容，直接跳过鉴权
# myisam-recover-options: 旧文件可能标记为未正常关闭，让服务器自动修复
mariadbd --user=root --datadir="$WORK/datadir" --socket="$SOCK" \
  --skip-networking --pid-file="$PIDFILE" --log-error="$WORK/error.log" \
  --skip-grant-tables --key_buffer_size=64M \
  --myisam-recover-options=FORCE,BACKUP > "$WORK/stdout.log" 2>&1 &

for _ in $(seq 1 60); do
  mariadb --socket="$SOCK" -e "SELECT 1" >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket="$SOCK" -e "SELECT 1" >/dev/null 2>&1 || {
  echo "启动失败，见 $WORK/error.log"; tail -20 "$WORK/error.log"; exit 1; }

echo "==> 导出全库 SQL"
mkdir -p "$OUT"
mariadb-dump --socket="$SOCK" --default-character-set=utf8mb4 \
  --databases msdt --lock-tables=false --complete-insert --skip-add-locks \
  --result-file="$OUT/msdt_full.sql"

echo "==> 重建存储过程 / 导出 CSV"
python3 tools/export_routines.py --socket "$SOCK"
python3 tools/export_tables.py --socket "$SOCK"

echo "==> 回灌校验：把导出的 SQL 重新载入 msdt_verify 再逐表比对"
mariadb --socket="$SOCK" -e "DROP DATABASE IF EXISTS msdt_verify"
sed 's/`msdt`/`msdt_verify`/g' "$OUT/msdt_full.sql" |
  mariadb --socket="$SOCK" --default-character-set=utf8mb4
python3 tools/verify_roundtrip.py --socket "$SOCK" --left msdt --right msdt_verify

echo "==> 完成。停止实例"
mariadb --socket="$SOCK" -e "SHUTDOWN" 2>/dev/null || kill "$(cat "$PIDFILE")" 2>/dev/null || true
