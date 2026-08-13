# msdt/ 数据恢复与导出说明

## 这批文件是什么

`msdt/` 里是 **MySQL 5.x 的 `mysql` 系统库物理文件**，直接从数据目录拷出来的，
共 24 张表、72 个文件：

| 后缀 | 含义 |
| --- | --- |
| `.frm` | 表结构定义（二进制） |
| `.MYD` | MyISAM 数据文件 |
| `.MYI` | MyISAM 索引文件 |
| `.CSV` / `.CSM` | CSV 引擎的日志表（`general_log`、`slow_log`，均为空） |

这些是二进制文件，文本编辑器打不开；必须先由 MySQL/MariaDB 服务器挂载，
再导出成 SQL / CSV。

**真正有价值的内容在 `proc` 表里：`coolroid` 库的 47 个存储过程**，
是一套餐饮 POS 系统的报表和点单逻辑（销售分析、提成、并台转台、结账等）。
其余 `help_*` 共 2191 行是 MySQL 自带的帮助文档，`user` / `db` / `proxies_priv`
是当时的账号权限记录。

## 为什么不能用 MySQL 8 直接打开

MySQL 8.0 移除了 `.frm` 文件支持（表结构改存数据字典），把这批文件放进
MySQL 8 的数据目录，表是认不出来的。

**MariaDB 10.x 至今仍支持 `.frm` + MyISAM**，所以这里用 MariaDB 10.11 来挂载。
另外这些文件是 `mysql` 系统库，其表结构与新版服务器自带的 `mysql` 库不一致，
**不能直接覆盖**（会导致服务器起不来）；正确做法是把它们当成一个**普通库**
（这里叫 `msdt`）挂上去，再从中读数据。

## 一键复现

```bash
sudo apt-get install -y mariadb-server mariadb-client
bash tools/restore_msdt.sh            # 默认读 msdt/，产物写到 dump/
```

脚本做四件事：初始化一个临时实例 → 把文件当作库 `msdt` 挂载 → 导出 →
把导出的 SQL 回灌到 `msdt_verify` 并逐表校验。全程在 `/tmp` 下操作，
不改动 `msdt/` 原文件。

## 导出产物（`dump/`）

| 文件 | 说明 |
| --- | --- |
| `msdt_full.sql` | 全库 24 张表的结构 + 数据，可直接 `source` 回灌 |
| `coolroid_routines.sql` | **47 个存储过程的 `CREATE PROCEDURE`，忠实还原原始代码** |
| `coolroid_routines_compat.sql` | 同上，但改写了新版保留字，可在 MariaDB 10.6+ / MySQL 8 上执行 |
| `routines/*.sql` | 每个存储过程单独一个文件，便于阅读和 diff |
| `csv/*.csv` | 8 张非空表的 UTF-8 CSV，文本编辑器 / Excel 可直接打开 |

全部为 UTF-8 编码，中文正常显示（源库字符集为 `utf8` / `utf8_general_ci`）。

### 存储过程为什么要另外重建

`mysqldump --routines` 只能导出服务器上**真实存在**的库的例程。这里目标库
`coolroid` 本身并不存在，我们只有记录着它的 `mysql.proc` 表，所以
`tools/export_routines.py` 从 `proc` 表的各列（`param_list`、`body`、`definer`、
`sql_mode` 等）自行拼装出 `CREATE PROCEDURE` 语句。

导入方式：

```bash
mysql -u root -p --default-character-set=utf8mb4 < dump/coolroid_routines.sql
```

脚本里已带 `DELIMITER`、逐个例程的 `SET sql_mode`、以及 `DROP ... IF EXISTS`，
可重复执行。过程名带库名前缀 `coolroid.`，需先建好该库。

## 已知问题：`rows` 在新版中是保留字

3 个存储过程（`flush_order`、`join_table`、`join_table_1`）把 `rows` 用作变量名。
这在原来的 MySQL 5.x 上没问题，但 **MariaDB 10.6+ 和 MySQL 8.0.2+ 已把 `rows`
列为保留字**，直接执行会报 `ERROR 1064`。

- `coolroid_routines.sql`：**保持原样**，是源码的忠实副本。在 MariaDB 10.11 上
  实测 44/47 成功，上述 3 个报 1064。
- `coolroid_routines_compat.sql`：把这 3 个过程中的 `rows` 加上反引号
  （共 11 处，`from_rows` / `dest_rows` 等不受影响），实测 **47/47 全部成功**。

两份文件的差异仅限于这 11 处加反引号，可用 `diff` 核对。若目标是 MySQL 5.x，
用忠实版；若要迁到新版本，用兼容版。

## 校验结果

导出不是"跑完就算"，做了三项验证：

1. **全库回灌一致性** —— 把 `msdt_full.sql` 重新载入另一个库，逐表比对行数和
   内容摘要：**24/24 张表一致**（`tools/verify_roundtrip.py`）。
2. **存储过程文件保真** —— 从 `dump/routines/*.sql` 反向抽出过程体，与数据库中
   `proc.body` 逐字符比对：**47/47 完全一致**。
3. **可执行性** —— 兼容版实际载入服务器，`information_schema.ROUTINES`
   确认 **47 个例程全部建成**。

> 注：不要用 `CHECKSUM TABLE` 来判断导出是否无损。它按存储引擎的**物理行序**
> 累加，MyISAM 原始文件和重新导入后的行序不同，数据完全一样也会得出不同的值
> （本例中 `proc` 和 `proxies_priv` 就是如此）。`verify_roundtrip.py` 改用与
> 顺序无关的「每行 CRC32 求和」。

> 注：`c_period_sales` 和 `sales_periods` 载入后，`ROUTINE_DEFINITION` 与原始
> body 的文本表示略有不同——它们的字符串字面量里含真实换行和制表符，服务器在
> `CREATE` 时会重新序列化成 `\n`、`\t` 转义。这是等价写法（`'a<换行>b' = 'a\nb'`
> 为真），不是数据丢失；导出的 `.sql` 文件里保留的仍是原始形式。

## 工具

| 脚本 | 用途 |
| --- | --- |
| `tools/restore_msdt.sh` | 全流程：挂载 → 导出 → 校验 |
| `tools/export_routines.py` | 从 `proc` 表重建 `CREATE PROCEDURE`，含兼容版 |
| `tools/export_tables.py` | 各表导出为 UTF-8 CSV |
| `tools/verify_roundtrip.py` | 与行序无关的两库数据比对 |

## 安全提示

`dump/csv/user.csv` 和 `msdt_full.sql` 含原库的账号与**密码哈希**
（`root@%`，MySQL 4.1+ 的 41 位 `*ABC...` 格式）。这类哈希可被离线爆破，
若该口令在别处仍在使用，建议尽快更换。
