-- PROCEDURE coolroid.sales_analysis
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`sales_analysis`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int)
BEGIN
	DECLARE sales_detail_total,service_total,discount_total,return_item_total,should_total,actual_total,tax_total DOUBLE;
	select ifnull(sum(actual_price),0) into sales_detail_total from history_order_detail where is_return_item=0 and menu_item_id>0 and  order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid);
	select ifnull(sum(service_amount),0) into service_total from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid;
	select sum(ifnull(discount_amount,0)) into discount_total from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid ;
	select sum(abs(ifnull(actual_price,0))) into return_item_total from history_order_detail where (is_return_item=1 OR quantity<0) and menu_item_id>0 and return_time>=s_time and return_time<=e_time;
	select ifnull(sum(should_amount),0) into should_total from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid;
	select ifnull(sum(actual_amount),0) into actual_total from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid;
	select ifnull(sum(tax_amount),0) into tax_total from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid;
  select round(sales_detail_total,2),round(service_total,2),round(discount_total,2),round(return_item_total,2),round(should_total,2),round(actual_total,2),round(tax_total,2); 

END;;
DELIMITER ;
