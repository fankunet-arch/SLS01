-- PROCEDURE coolroid.sales_analysis_kaitailv
-- definer: root@%
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `coolroid`.`sales_analysis_kaitailv`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int)
BEGIN
	DECLARE table_num ,actual_table_num,actual_cus_num,actual_seat_num INT;
	SELECT (SELECT COUNT(*) from `tables` WHERE table_status != 6) INTO table_num;
	SELECT (SELECT sum(seat_num) from `tables` WHERE table_status != 6) INTO actual_seat_num;
SELECT SUM(customer_num)as cusNum INTO actual_cus_num
FROM(SELECT DISTINCT order_head_id,customer_num FROM history_order_head
WHERE order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid)t;
select count(distinct(order_head_id)) into actual_table_num 
from history_order_head where order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid ;
	SELECT table_num ,actual_table_num,actual_cus_num,actual_seat_num,
actual_cus_num*1/actual_seat_num as shangzuolv,
actual_table_num*1/table_num as kaitailv;
END;;
DELIMITER ;
