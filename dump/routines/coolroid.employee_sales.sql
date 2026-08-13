-- PROCEDURE coolroid.employee_sales
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`employee_sales`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN
select emp_id,emp_name,total,cus_total,round(total/cus_total,2) 
as cus_avg,checks,round(total/checks,2) as checks_avg,
tables,round(total/tables,2) as tables_avg 
from (select open_employee_id as emp_id,open_employee_name as emp_name,
sum(should_amount) as total,
count(order_head_id) as checks,count(distinct(order_head_id)) as tables 
from history_order_head where order_end_time>=s_time 
and order_end_time<=e_time and rvc_center_id>=s_rvcid 
and rvc_center_id<=e_rvcid and open_employee_id>=s_number 
and open_employee_id<=e_number group by open_employee_id)as tableone
LEFT JOIN(select open_employee_id as emp_id1,SUM(customer_num)as cus_total
FROM(SELECT open_employee_id,customer_num FROM history_order_head 
where order_end_time>=s_time 
and order_end_time<=e_time and rvc_center_id>=s_rvcid 
and rvc_center_id<=e_rvcid and open_employee_id>=s_number 
and open_employee_id<=e_number GROUP BY order_head_id)ttt1 GROUP BY emp_id1
)ttt2 ON ttt2.emp_id1=tableone.emp_id
 order by emp_id;
END;;
DELIMITER ;
