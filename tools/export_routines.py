#!/usr/bin/env python3
"""从 mysql.proc 表重建可执行的 CREATE PROCEDURE / CREATE FUNCTION 语句。

mysqldump --routines 只能导出服务器上真实存在的库；本例中 msdt/ 只是拷贝出来的
mysql 系统库文件，目标库 coolroid 本身并不存在，所以例程必须从 proc 表的各列
自行拼装。用法见 docs/README-msdt-export.md。
"""

import argparse
import os
import subprocess
import sys
import xml.etree.ElementTree as ET

# proc 表中需要读取的列，顺序即拼装 DDL 时的引用顺序
FIELDS = [
    "db", "name", "type", "specific_name", "language", "sql_data_access",
    "is_deterministic", "security_type", "param_list", "returns", "body",
    "definer", "created", "modified", "sql_mode", "comment",
    "character_set_client", "collation_connection", "db_collation",
]

DATA_ACCESS = {
    "CONTAINS_SQL": "CONTAINS SQL",
    "NO_SQL": "NO SQL",
    "READS_SQL_DATA": "READS SQL DATA",
    "MODIFIES_SQL_DATA": "MODIFIES SQL DATA",
}

# 原库是 MySQL 5.x，其中 rows 还是普通标识符；MariaDB 10.6+ 和 MySQL 8.0.2+
# 把它列为保留字，用作变量名会报 1064。兼容版把这些词加上反引号。
RESERVED_IN_NEWER = ["rows"]

IDENT_CHARS = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_$")


def quote_reserved(body, words):
    """给 body 中作为裸标识符出现的保留字加反引号。

    按字符扫描而不是用正则，以便跳过字符串字面量、反引号标识符和注释——
    这些位置里的同名文本不能改动。返回 (新 body, 替换次数)。
    """
    targets = {w.lower() for w in words}
    out, i, n, hits = [], 0, len(body), 0
    while i < n:
        c = body[i]
        # 字符串字面量：'...' 或 "..."，处理 \ 转义和 '' 双写
        if c in "'\"":
            quote = c
            out.append(c)
            i += 1
            while i < n:
                if body[i] == "\\" and i + 1 < n:
                    out.append(body[i:i + 2])
                    i += 2
                    continue
                if body[i] == quote:
                    if i + 1 < n and body[i + 1] == quote:
                        out.append(quote * 2)
                        i += 2
                        continue
                    out.append(quote)
                    i += 1
                    break
                out.append(body[i])
                i += 1
            continue
        # 已经是反引号标识符，原样保留
        if c == "`":
            out.append(c)
            i += 1
            while i < n:
                out.append(body[i])
                if body[i] == "`":
                    i += 1
                    break
                i += 1
            continue
        # 行注释 -- 或 #，块注释 /* */
        if body.startswith("--", i) or c == "#":
            end = body.find("\n", i)
            end = n if end < 0 else end
            out.append(body[i:end])
            i = end
            continue
        if body.startswith("/*", i):
            end = body.find("*/", i + 2)
            end = n if end < 0 else end + 2
            out.append(body[i:end])
            i = end
            continue
        # 标识符：整词取出后再判断是否需要加引号
        if c in IDENT_CHARS:
            j = i
            while j < n and body[j] in IDENT_CHARS:
                j += 1
            word = body[i:j]
            # 紧跟 . 或 ( 的是限定名或函数调用，不是待改的变量名
            k = j
            while k < n and body[k] in " \t":
                k += 1
            following = body[k] if k < n else ""
            if word.lower() in targets and following not in (".", "("):
                out.append("`" + word + "`")
                hits += 1
            else:
                out.append(word)
            i = j
            continue
        out.append(c)
        i += 1
    return "".join(out), hits


def query_xml(socket, sql):
    """执行查询并把 --xml 结果解析成 dict 列表。

    例程体里含换行、制表符和引号，TSV 输出无法安全还原，XML 由客户端负责转义。
    """
    out = subprocess.run(
        ["mariadb", "--socket", socket, "--default-character-set=utf8mb4",
         "--xml", "-e", sql],
        capture_output=True, check=True,
    ).stdout.decode("utf-8")
    rows = []
    for row in ET.fromstring(out).findall("row"):
        rec = {}
        for field in row.findall("field"):
            # xsi:nil="true" 的字段值为 NULL
            rec[field.get("name")] = field.text if field.text is not None else ""
        rows.append(rec)
    return rows


def quote_ident(name):
    return "`" + name.replace("`", "``") + "`"


def quote_str(value):
    return "'" + value.replace("\\", "\\\\").replace("'", "''") + "'"


def quote_definer(definer):
    """把 proc.definer 的 user@host 转成反引号形式；host 缺失时按 % 处理。"""
    user, _, host = definer.rpartition("@")
    if not user:
        user, host = definer, "%"
    return quote_ident(user) + "@" + quote_ident(host)


def build_ddl(r):
    """拼装单个例程的 CREATE 语句（不含分隔符）。"""
    head = "CREATE DEFINER=%s %s %s(%s)" % (
        quote_definer(r["definer"]), r["type"],
        quote_ident(r["db"]) + "." + quote_ident(r["name"]), r["param_list"],
    )
    lines = [head]
    if r["type"] == "FUNCTION" and r["returns"]:
        lines.append("RETURNS " + r["returns"])
    if r["is_deterministic"] == "YES":
        lines.append("DETERMINISTIC")
    # CONTAINS SQL 是默认值，写出来只是噪音
    if r["sql_data_access"] != "CONTAINS_SQL":
        lines.append(DATA_ACCESS[r["sql_data_access"]])
    if r["security_type"] == "INVOKER":
        lines.append("SQL SECURITY INVOKER")
    if r["comment"]:
        lines.append("COMMENT " + quote_str(r["comment"]))
    lines.append(r["body"])
    return "\n".join(lines)


def write_bundle(rows, path):
    """写出一个可直接 source 的汇总脚本。"""
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("-- 由 mysql.proc 重建的存储过程 / 函数\n")
        f.write("-- 源文件: msdt/proc.MYD (MyISAM)，共 %d 个例程\n" % len(rows))
        f.write("-- 生成方式: tools/export_routines.py\n\n")
        f.write("/*!40101 SET NAMES utf8mb4 */;\n")
        f.write("SET @OLD_SQL_MODE=@@SQL_MODE;\n\n")
        for r in rows:
            f.write("-- %s\n" % ("-" * 70))
            f.write("-- %s %s.%s\n" % (r["type"], r["db"], r["name"]))
            f.write("-- 创建时间: %s   修改时间: %s\n" % (r["created"], r["modified"]))
            f.write("-- %s\n" % ("-" * 70))
            f.write("SET SESSION sql_mode = %s;\n" % quote_str(r["sql_mode"]))
            f.write("DROP %s IF EXISTS %s.%s;\n" % (
                r["type"], quote_ident(r["db"]), quote_ident(r["name"])))
            f.write("DELIMITER ;;\n")
            f.write(build_ddl(r))
            f.write(";;\nDELIMITER ;\n\n")
        f.write("SET SESSION sql_mode = @OLD_SQL_MODE;\n")


def write_individual(rows, outdir):
    """每个例程单独一个 .sql，便于阅读和 diff。"""
    os.makedirs(outdir, exist_ok=True)
    for r in rows:
        path = os.path.join(outdir, "%s.%s.sql" % (r["db"], r["name"]))
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write("-- %s %s.%s\n" % (r["type"], r["db"], r["name"]))
            f.write("-- definer: %s\n" % r["definer"])
            f.write("-- sql_mode: %s\n" % (r["sql_mode"] or "(空)"))
            f.write("-- charset: %s / %s / %s\n\n" % (
                r["character_set_client"], r["collation_connection"],
                r["db_collation"]))
            f.write("DELIMITER ;;\n")
            f.write(build_ddl(r))
            f.write(";;\nDELIMITER ;\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--socket", default="/tmp/msdt.sock")
    ap.add_argument("--table", default="msdt.proc",
                    help="proc 表所在位置，默认 msdt.proc")
    ap.add_argument("--bundle", default="dump/coolroid_routines.sql")
    ap.add_argument("--outdir", default="dump/routines")
    ap.add_argument("--compat-bundle", default="dump/coolroid_routines_compat.sql",
                    help="额外生成一份给 MariaDB 10.6+/MySQL 8 的兼容版")
    args = ap.parse_args()

    sql = "SELECT %s FROM %s ORDER BY db, type, name" % (
        ", ".join(FIELDS), args.table)
    rows = query_xml(args.socket, sql)
    if not rows:
        sys.exit("proc 表为空，没有可导出的例程")

    os.makedirs(os.path.dirname(args.bundle) or ".", exist_ok=True)
    write_bundle(rows, args.bundle)
    write_individual(rows, args.outdir)
    print("导出 %d 个例程 -> %s 及 %s/" % (len(rows), args.bundle, args.outdir))

    if args.compat_bundle:
        patched, changed = [], []
        for r in rows:
            body, hits = quote_reserved(r["body"], RESERVED_IN_NEWER)
            if hits:
                r = dict(r, body=body)
                changed.append("%s(%d处)" % (r["name"], hits))
            patched.append(r)
        write_bundle(patched, args.compat_bundle)
        print("兼容版 -> %s；改写: %s" % (
            args.compat_bundle, ", ".join(changed) if changed else "无"))


if __name__ == "__main__":
    main()
