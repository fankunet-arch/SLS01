-- PROCEDURE coolroid.employee_item_sales
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`employee_item_sales`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN
	select menu_item_id,menu_item_name,product_price,unit,ifnull(sum(quantity),0) as sum_qq,ifnull(sum(actual_price),0) as sum_pp from history_order_detail where menu_item_id>0 and is_return_item=0 and  order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid) and order_employee_id>=s_number and order_employee_id<=e_number group by menu_item_id;
END;;
DELIMITER ;
