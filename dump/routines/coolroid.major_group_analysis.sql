-- PROCEDURE coolroid.major_group_analysis
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`major_group_analysis`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int)
BEGIN
	BEGIN
	DECLARE sum_q float ;
	DECLARE sum_p double ;
	select sum(quantity),sum(actual_price) into sum_q,sum_p 
from history_order_detail where menu_item_id>0 and is_return_item=0 
and  order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid);
		select a.major_group_id as 'ID',`major_group_name` AS '名称',sum(count) AS '数量',sum(count_per) AS '数量百分比(%)',sum(total) AS '金额',sum(total_per) AS '金额百分比(%)' from ((select major_group_id,count,count_per,total,total_per from ((select major_group_id,0 as count,0 as count_per,0 as total,0 as total_per from major_group) union (select major_group,sum(quantity),(round(sum(quantity)/sum_q*100,2)),sum(actual_price),(round(sum(actual_price)/sum_p*100,2)) from history_order_detail left join menu_item on history_order_detail.menu_item_id=menu_item.item_id where menu_item_id>0 and is_return_item=0 and  order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid) group by major_group)) as tableone order by major_group_id,count desc) as a left join (select major_group_id,`major_group_name` from major_group) as b on a.major_group_id=b.major_group_id) group by a.major_group_id;
END;
END;;
DELIMITER ;
