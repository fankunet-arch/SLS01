-- PROCEDURE coolroid.check_detail
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`check_detail`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN
	select a.order_head_id,a.check_id,CONCAT(a.table_name,'/',CONVERT(a.check_id,CHAR))AS table_name,a.customer_num,a.actual_amount,a.should_amount,a.service_amount,a.discount_amount,  
ifnull(aa.major1,0) as major1 ,ifnull(bb.major2,0) as major2 ,ifnull(cc.major3,0) as major3,
ifnull(dd.major4,0) as major4  ,ifnull(b.shipin,0) as tender1,ifnull(c.shipin,0) as tender2,
ifnull(d.shipin,0) as tender3,ifnull(e.shipin,0) as tender4 ,ifnull(f.shipin,0) as tender5 ,ifnull(g.shipin,0) as tender6 
from history_order_head as a 
left join (select order_head_id,check_id,sum(total) as shipin 
from payment where tender_media_id=1 group by order_head_id,check_id) as b on a.order_head_id=b.order_head_id and a.check_id=b.check_id   
left join (select order_head_id,check_id,sum(total) as shipin 
from payment where tender_media_id=2 group by order_head_id,check_id) as c on a.order_head_id=c.order_head_id and a.check_id=c.check_id   
left join (select order_head_id,check_id,sum(total) as shipin 
from payment where tender_media_id=3 group by order_head_id,check_id) as d on a.order_head_id=d.order_head_id and a.check_id=d.check_id   
left join (select order_head_id,check_id,sum(total) as shipin 
from payment where tender_media_id=4 group by order_head_id,check_id) as e on a.order_head_id=e.order_head_id and a.check_id=e.check_id  
left join (select order_head_id,check_id,sum(total) as shipin 
from payment where tender_media_id=5 group by order_head_id,check_id) as f on a.order_head_id=f.order_head_id and a.check_id=f.check_id   
left join (select order_head_id,check_id,sum(total) as shipin 
from payment where tender_media_id=6 group by order_head_id,check_id) as g on a.order_head_id=g.order_head_id and a.check_id=g.check_id 
left join (select a1.order_head_id,a1.check_id,sum(a1.actual_price) 
as major1 from history_order_detail as a1  left join menu_item 
on menu_item.item_id=a1.menu_item_id  where a1.menu_item_id>0 and a1.is_return_item=0 
and menu_item.major_group=1 group by a1.order_head_id,a1.check_id) as aa 
on  a.order_head_id=aa.order_head_id and a.check_id=aa.check_id  
left join (select a1.order_head_id,a1.check_id,sum(a1.actual_price) 
as major2 from history_order_detail as a1  left join menu_item on menu_item.item_id=a1.menu_item_id  
where a1.menu_item_id>0 and a1.is_return_item=0 and menu_item.major_group=2 
group by a1.order_head_id,a1.check_id) as bb on  a.order_head_id=bb.order_head_id 
and a.check_id=bb.check_id  
left join (select a1.order_head_id,a1.check_id,sum(a1.actual_price) 
as major3 from history_order_detail as a1  left join menu_item on menu_item.item_id=a1.menu_item_id  
where a1.menu_item_id>0 and a1.is_return_item=0 and menu_item.major_group=3 
group by a1.order_head_id,a1.check_id) as cc on  a.order_head_id=cc.order_head_id 
and a.check_id=cc.check_id  
left join (select a1.order_head_id,a1.check_id,sum(a1.actual_price) 
as major4 from history_order_detail as a1  
left join menu_item on menu_item.item_id=a1.menu_item_id  
where a1.menu_item_id>0 and a1.is_return_item=0 and menu_item.major_group=4 
group by a1.order_head_id,a1.check_id) as dd on  a.order_head_id=dd.order_head_id 
and a.check_id=dd.check_id    
where a.order_end_time>s_time and order_end_time<e_time ORDER BY a.order_head_id;
END;;
DELIMITER ;
