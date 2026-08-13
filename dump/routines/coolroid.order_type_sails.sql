-- PROCEDURE coolroid.order_type_sails
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`order_type_sails`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int)
BEGIN
	DECLARE should_total DOUBLE;
	DECLARE checks_total,customer_total,tables_total FLOAT;
	select ifnull(sum(should_amount),0),count(*),
count(distinct(order_head_id)) into should_total,checks_total,tables_total 
from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid 
and rvc_center_id<=e_rvcid;
  select ifnull(sum(customer_num),0) into customer_total FROM
(SELECT customer_num from history_order_head where order_end_time>=s_time 
and order_end_time<=e_time and rvc_center_id>=s_rvcid 
and rvc_center_id<=e_rvcid GROUP BY order_head_id)tttTmp;
select count(*),count(distinct(order_head_id)) into checks_total,tables_total 
from history_order_head where order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid ;
select order_type_id,order_type_name,ifnull(sales,0),
ifnull(concat(round(sales/should_total*100,2),'%'),'0.00%') as '% of Ttl',
ifnull(guests,0),ifnull(concat(round(guests/customer_total*100,2),'%'),'0.00%') as '% if Ttl',
ifnull(round(sales/guests,2),0.00) as 'Avg/Guest',ifnull(checks,0),
ifnull(concat(round(checks/checks_total*100,2),'%'),'0.00%') as '% of Ttl',
ifnull(round(sales/checks,2),0.00) as 'Avg/Chk',ifnull(tables,0),
ifnull(concat(round(tables/tables_total*100,2),'%'),'0.00%') as '% of Ttl',
ifnull(round(sales/tables,2),0.00) as 'Avg/Tbl',ifnull(time_total,0),
ifnull(round(time_total/tables,2),0.00) as 'Avg/Time' 
from (select eat_type,sum(should_amount) as sales,
count(*) as checks,
count(distinct(order_head_id)) as tables from history_order_head 
where order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid group by eat_type) 
as tableone 
LEFT JOIN(SELECT eat_type,SUM(customer_num)as guests FROM (SELECT eat_type,customer_num
FROM history_order_head where order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid GROUP BY order_head_id)tmpT1 GROUP BY eat_type)tmpT 
ON tableone.eat_type = tmpT.eat_type
right outer join order_types on tableone.eat_type=order_types.order_type_id 
left outer join (select eat_type,sum(eat_time) as time_total 
from (select order_head_id,eat_type,TimeStampDiff(MINUTE,min(order_end_time),max(order_end_time)) as eat_time 
from history_order_head where order_end_time>=s_time and order_end_time<=e_time 
and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid group by order_head_id) as tablea group by eat_type) 
as timetable on order_types.order_type_id=timetable.eat_type;
END;;
DELIMITER ;
