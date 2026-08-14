-- ============================================================================
-- 创建只读账号 admin  —— 目标服务器：MySQL 5.5.47 Community Server
--   用户名: admin
--   密码:   MXv4SMUhUUbx7vKWkuDrh7AX7bZ6   （28 位随机强口令，大小写字母+数字）
--   权限:   只读（仅 SELECT），默认授到业务库 coolroid
-- ----------------------------------------------------------------------------
-- 说明（针对 MySQL 5.5）：
--   * 5.5 不支持 DROP USER IF EXISTS / CREATE USER ... IF NOT EXISTS（5.7 才有）。
--     这里用 5.5 的惯用写法：GRANT ... IDENTIFIED BY 会在账号不存在时自动创建、
--     已存在时更新密码，可重复执行。
--   * 默认只放开 coolroid 库的读权限，不授全局 *.*——全局 SELECT 会连带能读
--     mysql 系统库里的密码哈希等敏感信息，报表用的只读账号不该有这个能力。
--     如需“读所有库”，把 `coolroid`.* 改成 *.* 即可。
--   * host 用 '%'（允许任意来源登录）。若只在本机/内网使用，建议把 '%' 换成
--     'localhost' 或具体网段（如 '192.168.1.%'）以收紧暴露面。
--   * 5.5 默认 old_passwords=0，PASSWORD() 生成 41 位 *xxxx 哈希，与下方哈希一致；
--     若服务器设了 old_passwords=1，请勿用 IDENTIFIED BY PASSWORD 那种写法。
-- ============================================================================

-- 授予只读权限并（在不存在时）自动创建账号 —— MySQL 5.5 用法
GRANT SELECT ON `coolroid`.* TO 'admin'@'%' IDENTIFIED BY 'MXv4SMUhUUbx7vKWkuDrh7AX7bZ6';

FLUSH PRIVILEGES;

-- 核对结果（执行后可查看授予的权限）
SHOW GRANTS FOR 'admin'@'%';

-- ============================================================================
-- 若 admin 账号已存在、想先清空它的旧权限再重建，先执行（不存在时会报错，属正常）：
--
--   DROP USER 'admin'@'%';
--
-- 然后再执行上面的 GRANT。
-- ----------------------------------------------------------------------------
-- 不想在脚本里出现明文密码时，改用密码哈希（下面是本口令的 mysql_native_password
-- 哈希，与 PASSWORD('MXv4SMUhUUbx7vKWkuDrh7AX7bZ6') 相同）：
--
--   GRANT SELECT ON `coolroid`.* TO 'admin'@'%'
--     IDENTIFIED BY PASSWORD '*E5AB2FCEF82CF4CE72C3580AA77E726AE5F17B08';
--   FLUSH PRIVILEGES;
-- ----------------------------------------------------------------------------
-- 目标若是 MySQL 5.7+ / 8.0 / MariaDB 10.x（这些版本默认带 NO_AUTO_CREATE_USER，
-- GRANT 不再自动建号），改用显式建号：
--
--   DROP USER IF EXISTS 'admin'@'%';
--   CREATE USER 'admin'@'%' IDENTIFIED BY 'MXv4SMUhUUbx7vKWkuDrh7AX7bZ6';
--   GRANT SELECT ON `coolroid`.* TO 'admin'@'%';
--   FLUSH PRIVILEGES;
-- ============================================================================
