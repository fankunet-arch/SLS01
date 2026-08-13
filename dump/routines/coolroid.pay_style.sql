-- PROCEDURE coolroid.pay_style
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`pay_style`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int)
BEGIN
	DECLARE sum_total INT default 0;
	select sum(total) into sum_total from payment where order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid);
	select tender_media.tender_media_id,tender_media_name,ifnull(total,0) AS total,
IFNULL(round(ifnull(total,0)/sum_total*100,2),0) as total_avg,round(total*extra_amout/100,2)  as sum_extra
from (select tender_media_id,round(sum(total),2) as total from payment  where order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid) group by tender_media_id) as a right outer join tender_media on tender_media.tender_media_id=a.tender_media_id;
END;;
DELIMITER ;
