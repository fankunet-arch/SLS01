-- PROCEDURE coolroid.customer_num
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`customer_num`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN
SELECT SUM(customer_num)as cusNum 
FROM(SELECT DISTINCT order_head_id,customer_num FROM history_order_head
WHERE order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid
)t;
END;;
DELIMITER ;
