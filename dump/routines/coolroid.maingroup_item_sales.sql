-- PROCEDURE coolroid.maingroup_item_sales
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`maingroup_item_sales`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN
	DECLARE sum_q float default 0;
	DECLARE sum_p double default 0;
	select sum(quantity),sum(actual_price) into sum_q,sum_p from history_order_detail,menu_item,item_main_group where order_head_id in 
(select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid) and item_id=menu_item_id 
and main_group_id>=s_number and main_group_id<=e_number and is_return_item=0 and slu_id=second_group_id AND second_group_id != -1;
	select menu_item_id,menu_item_name,unit,product_price,sum_qq,
(round(sum_qq/sum_q*100,2)) as sum_qq_avg,sum_pp,
(round(sum_pp/sum_p*100,2)) as sum_pp_avg from (select menu_item_id,menu_item_name,
unit,product_price,round(ifnull(sum(quantity),0),2) as sum_qq,ifnull(sum(actual_price),0) as sum_pp 
from history_order_detail,menu_item,item_main_group where menu_item_id>0 and item_id = menu_item_id and  order_head_id in (select distinct order_head_id 
from history_order_head where order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid and is_return_item=0) and main_group_id>=s_number 
and main_group_id<=e_number and slu_id=second_group_id AND second_group_id != -1
 group by menu_item_id) as a ;
END;;
DELIMITER ;
