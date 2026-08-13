-- PROCEDURE coolroid.item_sales
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`item_sales`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN

	DECLARE sum_q float default 0;
	DECLARE sum_p double default 0;
	select sum(quantity),sum(actual_price) into sum_q,sum_p from history_order_detail 
where order_head_id in 
(select distinct order_head_id from history_order_head 
where order_end_time>=s_time and order_end_time<=e_time 

and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid) and menu_item_id>=s_number 
and menu_item_id<=e_number and is_return_item=0;

SELECT t1.*,
CASE
	WHEN t1.unit=menu_item.unit_2 THEN cost_2*sum_qq
	WHEN t1.unit=menu_item.unit_3 THEN cost_3*sum_qq
	WHEN t1.unit=menu_item.unit_4 THEN cost_4*sum_qq
	WHEN t1.unit=menu_item.unit_5 THEN cost_5*sum_qq
	ELSE cost_1*sum_qq END cost

 FROM menu_item,
	(select menu_item_id,menu_item.item_name1,unit,product_price,sum_qq,

(round(sum_qq/sum_q*100,2)) as sum_qq_avg,sum_pp,

(round(sum_pp/sum_p*100,2)) as sum_pp_avg from (select menu_item_id,menu_item_name,

unit,product_price,ifnull(sum(quantity),0) as sum_qq,ifnull(sum(actual_price),0) as sum_pp 

from history_order_detail where menu_item_id>0 and  order_head_id in (select distinct order_head_id 

from history_order_head where order_end_time>=s_time and order_end_time<=e_time 

and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid and is_return_item=0) 
and menu_item_id>=s_number 
and menu_item_id<=e_number group by menu_item_id,unit) as a 
LEFT JOIN menu_item ON menu_item.item_id = a.menu_item_id)t1
WHERE menu_item.item_id = t1.menu_item_id
;


END;;
DELIMITER ;
