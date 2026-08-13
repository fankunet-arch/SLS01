-- PROCEDURE coolroid.update_checknum
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`update_checknum`(IN device_id INT)
BEGIN
	DECLARE current_num,ncheck_end,ncheck_start INT;
	select check_start,check_end,check_num into ncheck_start,ncheck_end,current_num from user_workstations where workstations_id=device_id;
	IF current_num>=ncheck_end OR current_num<ncheck_start THEN
			UPDATE user_workstations SET check_num=check_start WHERE workstations_id=device_id;
	ELSE
			UPDATE user_workstations SET check_num=check_num+1 WHERE workstations_id=device_id;
	END IF;
END;;
DELIMITER ;
