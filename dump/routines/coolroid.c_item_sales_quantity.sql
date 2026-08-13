-- PROCEDURE coolroid.c_item_sales_quantity
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`c_item_sales_quantity`(IN `s_time` datetime,IN `e_time` datetime,IN  `major_group` int)
BEGIN
	select menu_item_id ,IFNULL(item_name1,menu_item_name),IFNULL(unit,'') as ut,sum(quantity) as qu,round(sum(actual_price),2),IF(condiment_belong_item<0, 1, 0) as bSet
	from history_order_detail 
    LEFT JOIN menu_item ON history_order_detail.menu_item_id=menu_item.item_id 
    LEFT JOIN history_order_head ON history_order_head.order_head_id=history_order_detail.order_head_id AND history_order_head.check_id=history_order_detail.check_id
	where menu_item_id>0 
	AND (menu_item.major_group=major_group OR(menu_item.major_group IS NULL AND major_group=-1) )AND is_return_item=0 AND order_end_time>=s_time and order_end_time<=e_time
	group by menu_item_id,ut,bSet
  ORDER BY qu DESC,menu_item_id ASC;
END;;
DELIMITER ;
