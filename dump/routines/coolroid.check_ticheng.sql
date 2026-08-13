-- PROCEDURE coolroid.check_ticheng
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`check_ticheng`(IN s_time datetime,IN e_time datetime,IN s_rvcid INT,IN e_rvcid INT,IN s_number INT,IN e_number INT)
BEGIN
drop table if exists miti;
create table miti(
    order_employee_id integer,
    order_employee_name varchar(50),
    actual_price double,
    quantity float,
    commission_value float,
    commission_type int
) engine memory;
insert into miti select history_order_detail.order_employee_id,history_order_detail.order_employee_name,history_order_detail.actual_price,
history_order_detail.quantity,menu_item.commission_value,menu_item.commission_type from history_order_detail left join menu_item on  
history_order_detail.menu_item_id=menu_item.item_id 
where history_order_detail.actual_price>0 and menu_item.commission_type>0 and history_order_detail.is_return_item=0 and history_order_detail.menu_item_id>0 and  order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid) and order_employee_id>=s_number and order_employee_id<=e_number;
select DISTINCT m.order_employee_id,employee.employee_last_name,a.quantity,a.jin1,b.actual_price,b.jin2,(ifnull(a.jin1,0)+ifnull(b.jin2,0)) as jin3 from 
(select distinct order_employee_id,order_employee_name from miti) as m left join 
((select order_employee_id,order_employee_name,sum(quantity) as quantity,sum(quantity*commission_value) as jin1 from miti where  commission_type=1 group by order_employee_id) as a)
on (m.order_employee_id=a.order_employee_id )  left join
((select order_employee_id,order_employee_name,sum(actual_price) as actual_price,sum(actual_price*commission_value) as jin2 from miti where  commission_type=2 group by order_employee_id) as b)
on (m.order_employee_id=b.order_employee_id )
LEFT JOIN employee ON employee.employee_id = m.order_employee_id
order by m.order_employee_id;
END;;
DELIMITER ;
