#!/usr/bin/env python3
"""比对两个库的数据是否一致（与物理行序无关）。

CHECKSUM TABLE 是按存储引擎的物理行序累加的，MyISAM 原始文件和重新导入后的
文件行序不同，即使数据完全一样也会得到不同的值。这里改用「每行 CRC32 求和」
这种与顺序无关的摘要，再加上行数，来判断导出/重载是否无损。
"""

import argparse
import subprocess
import sys
import xml.etree.ElementTree as ET


def run(socket, sql):
    out = subprocess.run(
        ["mariadb", "--socket", socket, "--default-character-set=utf8mb4",
         "--xml", "-e", sql],
        capture_output=True, check=True,
    ).stdout.decode("utf-8")
    return [[f.text if f.text is not None else "" for f in row.findall("field")]
            for row in ET.fromstring(out).findall("row")]


def digest_sql(schema, table, columns):
    # 逐列取 HEX 避免字符集/排序规则影响比较；NULL 用 0x02 占位以区别于空串
    parts = ",".join("COALESCE(HEX(`%s`),0x02)" % c for c in columns)
    return ("SELECT COUNT(*), COALESCE(SUM(CRC32(CONCAT_WS(0x01,%s))),0) "
            "FROM `%s`.`%s`" % (parts, schema, table))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--socket", default="/tmp/msdt.sock")
    ap.add_argument("--left", default="msdt")
    ap.add_argument("--right", default="msdt_verify")
    args = ap.parse_args()

    tables = [r[0] for r in run(
        args.socket,
        "SELECT TABLE_NAME FROM information_schema.TABLES "
        "WHERE TABLE_SCHEMA='%s' ORDER BY TABLE_NAME" % args.left)]
    if not tables:
        sys.exit("库 %s 中没有表" % args.left)

    bad = 0
    for t in tables:
        cols = [r[0] for r in run(
            args.socket,
            "SELECT COLUMN_NAME FROM information_schema.COLUMNS "
            "WHERE TABLE_SCHEMA='%s' AND TABLE_NAME='%s' "
            "ORDER BY ORDINAL_POSITION" % (args.left, t))]
        left = run(args.socket, digest_sql(args.left, t, cols))[0]
        right = run(args.socket, digest_sql(args.right, t, cols))[0]
        ok = left == right
        bad += 0 if ok else 1
        print("%-28s %-8s 行数 %s/%s  摘要 %s/%s" % (
            t, "一致" if ok else "不一致", left[0], right[0], left[1], right[1]))

    print("\n%d/%d 张表一致" % (len(tables) - bad, len(tables)))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
