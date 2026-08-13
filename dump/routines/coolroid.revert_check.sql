-- PROCEDURE coolroid.revert_check
-- definer: root@%
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `coolroid`.`revert_check`(IN headid INT,IN checkid INT)
BEGIN
	DECLARE tableid,cur_state INT DEFAULT 0;
	INSERT INTO order_head select * from history_order_head where order_head_id=headid;
	DELETE FROM history_order_head where order_head_id=headid;
	INSERT INTO order_detail select * from history_order_detail where order_head_id=headid;
	DELETE FROM history_order_detail where order_head_id=headid;
	UPDATE order_head SET status=0 WHERE order_head_id=headid;
	SELECT table_id into tableid from order_head where order_head_id=headid AND check_id=checkid;
	UPDATE tables SET table_status=2 WHERE table_id=tableid;
	UPDATE order_head SET edit_time=NOW() WHERE order_head_id=headid;
END;;
DELIMITER ;
