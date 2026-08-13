-- PROCEDURE coolroid.sail_pre_list
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`sail_pre_list`(IN `s_time` datetime,IN `e_time` datetime)
BEGIN
	select base.sail_employee_id,sail_employee_name,
(ifnull(sta4.ct,0)+ifnull(sta2.ct,0)+ifnull(sta3.ct,0)) as total,
ifnull(sta4.ct,0) as receive,ifnull(sta2.ct,0) as cancel,
ifnull(sta3.ct,0) as notre,base.amount 
from (((select sail_employee_id,sail_employee_name,sum(amount) as amount
 from pre_order where preorder_time>=s_time and preorder_time<=e_time 
group by sail_employee_id) as base left join 
(select sail_employee_id,count(*) as ct from pre_order 
where pre_order_status=2 group by sail_employee_id) as sta2 
on base.sail_employee_id=sta2.sail_employee_id) 
left join (select sail_employee_id,count(*) as ct from pre_order 
where pre_order_status=3 group by sail_employee_id) as sta3 
on base.sail_employee_id=sta3.sail_employee_id) 
left join (select sail_employee_id,count(*) as ct from pre_order 
where pre_order_status=4 group by sail_employee_id) as sta4 
on base.sail_employee_id=sta4.sail_employee_id;
END;;
DELIMITER ;
