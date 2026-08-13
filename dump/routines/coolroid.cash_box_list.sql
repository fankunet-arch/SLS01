-- PROCEDURE coolroid.cash_box_list
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`cash_box_list`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN
	declare sum_total DOUBLE;
	select round(sum(total),2) into sum_total from payment 
where payment_time>=s_time and payment_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid 
and pos_device_id>=s_number and pos_device_id<=e_number;
	select dev_id,dev_name,item_total,
(round(item_total*100/sum_total,2)) as per 
from (select payment_id,user_workstations.workstations_id as dev_id,
 user_workstations.pos_name as dev_name,ifnull(round(sum(total),2),0) as item_total 
from payment right join user_workstations on pos_device_id=workstations_id 
where payment_time>=s_time and payment_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid 
and pos_device_id>=s_number and pos_device_id<=e_number 
or payment_time is null group by dev_id) as tableone;
END;;
DELIMITER ;
