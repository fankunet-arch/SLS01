#!/usr/bin/env python3
"""把库中每张非空表导出为 UTF-8 CSV，方便用文本编辑器/Excel 直接查看。

SQL dump 适合回灌数据库，但不便于翻阅；CSV 补上这一块。含换行的长文本
（如 help_topic.description、proc.body）由 csv 模块负责加引号转义。
"""

import argparse
import csv
import os
import subprocess
import sys
import xml.etree.ElementTree as ET


def run_xml(socket, sql):
    out = subprocess.run(
        ["mariadb", "--socket", socket, "--default-character-set=utf8mb4",
         "--xml", "-e", sql],
        capture_output=True, check=True,
    ).stdout.decode("utf-8")
    root = ET.fromstring(out)
    rows = []
    for row in root.findall("row"):
        rec = []
        for field in row.findall("field"):
            # NULL 字段带 xsi:nil，导出成空串以外的标记会污染数据，这里统一留空
            rec.append(field.text if field.text is not None else "")
        rows.append(rec)
    return rows


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--socket", default="/tmp/msdt.sock")
    ap.add_argument("--schema", default="msdt")
    ap.add_argument("--outdir", default="dump/csv")
    args = ap.parse_args()

    tables = [r[0] for r in run_xml(
        args.socket,
        "SELECT TABLE_NAME FROM information_schema.TABLES "
        "WHERE TABLE_SCHEMA='%s' ORDER BY TABLE_NAME" % args.schema)]
    if not tables:
        sys.exit("库 %s 中没有表" % args.schema)

    os.makedirs(args.outdir, exist_ok=True)
    written, skipped = 0, []
    for t in tables:
        cols = [r[0] for r in run_xml(
            args.socket,
            "SELECT COLUMN_NAME FROM information_schema.COLUMNS "
            "WHERE TABLE_SCHEMA='%s' AND TABLE_NAME='%s' "
            "ORDER BY ORDINAL_POSITION" % (args.schema, t))]
        rows = run_xml(args.socket, "SELECT * FROM `%s`.`%s`" % (args.schema, t))
        if not rows:
            skipped.append(t)
            continue
        path = os.path.join(args.outdir, t + ".csv")
        with open(path, "w", encoding="utf-8", newline="") as f:
            w = csv.writer(f, lineterminator="\n")
            w.writerow(cols)
            w.writerows(rows)
        written += 1
        print("%-28s %d 行 -> %s" % (t, len(rows), path))

    print("\n导出 %d 张表；跳过 %d 张空表: %s" % (
        written, len(skipped), ", ".join(skipped)))


if __name__ == "__main__":
    main()
