-- PROCEDURE coolroid.trans_table
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`trans_table`(IN table_from INT,IN table_dest INT)
BEGIN
	DECLARE tmp_status INT DEFAULT 0;
	declare tmp_name varchar(10);
	SELECT table_status INTO tmp_status FROM tables WHERE table_id=table_from;
	SELECT table_name INTO tmp_name FROM tables WHERE table_id=table_dest;
	UPDATE order_head SET table_id=table_dest ,table_name=tmp_name WHERE table_id=table_from;
	UPDATE tables SET table_status=tmp_status WHERE table_id=table_dest;
	UPDATE tables SET table_status=1 WHERE table_id=table_from;
END;;
DELIMITER ;
