-- ============================================================================
-- 创建只读账号 admin
--   用户名: admin
--   密码:   admin123
--   权限:   只读（仅 SELECT），默认授到业务库 coolroid
-- ----------------------------------------------------------------------------
-- 说明：
--   * 默认只放开 coolroid 库的读权限，不授全局 *.*——全局 SELECT 会连带能读
--     mysql 系统库里的密码哈希等敏感信息，报表用的只读账号不该有这个能力。
--     如果确实需要“读所有库”，把下方“全局只读”一节取消注释、注释掉库级授权即可。
--   * host 用 '%'（允许任意来源登录）。若只在本机/内网使用，建议把 '%' 换成
--     'localhost' 或具体网段（如 '192.168.1.%'）以收紧暴露面。
--   * 语法适用于 MySQL 5.7.6+ / 8.0 / MariaDB 10.1.3+。更老的 MySQL 5.5/5.6
--     不支持 CREATE USER ... IF NOT EXISTS，请见文件末尾的“旧版 MySQL 写法”。
-- ============================================================================

-- 先删除同名账号，保证脚本可重复执行（首次运行时不存在也不会报错）
DROP USER IF EXISTS 'admin'@'%';

-- 创建账号并设置密码
CREATE USER 'admin'@'%' IDENTIFIED BY 'admin123';

-- ---- 库级只读：仅可读 coolroid 库中的所有表（默认启用）--------------------
GRANT SELECT ON `coolroid`.* TO 'admin'@'%';

-- ---- 全局只读：可读所有库（默认关闭，如需请取消下一行注释）----------------
-- GRANT SELECT ON *.* TO 'admin'@'%';

FLUSH PRIVILEGES;

-- 核对结果（执行后可查看授予的权限）
SHOW GRANTS FOR 'admin'@'%';

-- ============================================================================
-- 旧版 MySQL 写法（5.5 / 5.6，不支持 IF NOT EXISTS 和 CREATE USER ... BY）
--   如目标是老版本，改用下面这段：
--
--   GRANT SELECT ON `coolroid`.* TO 'admin'@'%' IDENTIFIED BY 'admin123';
--   FLUSH PRIVILEGES;
--
-- 或按密码哈希直接指定（admin123 的 mysql_native_password 哈希）：
--
--   GRANT SELECT ON `coolroid`.* TO 'admin'@'%'
--     IDENTIFIED BY PASSWORD '*01A6717B58FF5C7EAFFF6CB7C96F7428EA65FE4C';
--   FLUSH PRIVILEGES;
-- ============================================================================
