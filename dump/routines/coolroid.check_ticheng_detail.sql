-- PROCEDURE coolroid.check_ticheng_detail
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`check_ticheng_detail`(IN s_time datetime,IN e_time datetime,IN s_rvcid INT,IN e_rvcid INT,IN s_number INT,IN e_number INT)
BEGIN
drop table if exists miti;
create table miti(
    order_employee_id integer,
    order_employee_name varchar(50),
		menu_item_id int,
		menu_item_name VARCHAR(60),
    actual_price double,
    quantity float,
    commission_value float,
    commission_type int
) engine memory;
insert into miti select history_order_detail.order_employee_id,history_order_detail.order_employee_name,history_order_detail.menu_item_id,history_order_detail.menu_item_name,history_order_detail.actual_price,
history_order_detail.quantity,menu_item.commission_value,menu_item.commission_type from history_order_detail left join menu_item on  
history_order_detail.menu_item_id=menu_item.item_id 
where history_order_detail.actual_price>0 and menu_item.commission_type>0 and history_order_detail.is_return_item=0 and history_order_detail.menu_item_id>0 and  order_head_id in (select distinct order_head_id from history_order_head where order_end_time>=s_time and order_end_time<=e_time and rvc_center_id>=s_rvcid and rvc_center_id<=e_rvcid) and order_employee_id>=s_number and order_employee_id<=e_number;
select m.menu_item_id,m.menu_item_name,a.quantity,a.jin1,b.actual_price,b.jin2,(ifnull(a.jin1,0)+ifnull(b.jin2,0)) as jin3 from 
(select distinct menu_item_id,menu_item_name from miti GROUP BY menu_item_id) as m left join 
((select menu_item_id,sum(quantity) as quantity,sum(quantity*commission_value) as jin1 from miti where  commission_type=1 group by menu_item_id) as a)
on (m.menu_item_id=a.menu_item_id )  left join
((select menu_item_id,sum(actual_price) as actual_price,sum(actual_price*commission_value) as jin2 from miti where  commission_type=2 group by menu_item_id) as b)
on (m.menu_item_id=b.menu_item_id )
order by m.menu_item_id;
END;;
DELIMITER ;
