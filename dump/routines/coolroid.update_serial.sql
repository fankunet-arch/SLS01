-- PROCEDURE coolroid.update_serial
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`update_serial`()
BEGIN 
    DECLARE no_more_items,headid,cnt INT DEFAULT 0;  
    DECLARE curdate,lastdate int DEFAULT 0; 
    DECLARE cur CURSOR FOR select DISTINCT order_head_id FROM history_order_head where serial_id=0 order by order_end_time;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET no_more_items=1; 
        
    OPEN cur;
    FETCH cur INTO headid;
    while no_more_items < 1 do             
        select DATE_FORMAT(order_end_time,"%y%m%d") into curdate FROM history_order_head where order_head_id=headid LIMIT 0,1;
        if curdate = lastdate then
			set cnt = cnt + 1;
		else 
            set cnt = 1;
            set lastdate=curdate;
        end if;
        update history_order_head set serial_id = DATE_FORMAT(order_end_time,"%y%m%d")*10000 + cnt where order_head_id=headid;
        
        FETCH cur INTO headid;
    end while; 
    CLOSE cur;
END;;
DELIMITER ;
