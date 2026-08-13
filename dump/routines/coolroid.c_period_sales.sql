-- PROCEDURE coolroid.c_period_sales
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`c_period_sales`(IN `s_time` datetime,IN `e_time` datetime)
BEGIN
	DECLARE cur_state,line INT default 0;
	DECLARE pid INT;
	DECLARE pname varchar(30);
	DECLARE pstime,petime TIME;
	DECLARE sqlcmd,execsql varchar(5000);
	DECLARE sqlcond varchar(300);
	DECLARE cur CURSOR FOR SELECT period_id,period_name,start_time,end_time FROM periods;
	DECLARE CONTINUE HANDLER FOR NOT FOUND set cur_state=1 ;
	OPEN cur;
	REPEAT
		FETCH cur into pid,pname,pstime,petime;
			IF cur_state=0 THEN
				set line=line+1;
				IF pstime>petime THEN
					 set @sqlcond=concat('(time(order_end_time)>''',pstime,''' OR time(order_end_time)<''',petime,''')');
				ELSE
					 set @sqlcond=concat('(time(order_end_time) BETWEEN ''',pstime,''' AND ''',petime,''')');
				END IF;
				IF line=1 THEN
					set @sqlcmd=concat('select ',pid,' as period_id,''',pname,''' as period_name,sum(a.actual_amount) as total,sum(a.customer_num) as 
					customers_total from (select sum(actual_amount) as actual_amount,customer_num,order_head_id from history_order_head    
					where order_end_time>''',s_time,''' and order_end_time<=''',e_time,''' and ',@sqlcond,' group by order_head_id) as a ');
				ELSE
				  set @sqlcmd=concat(@sqlcmd,'\nunion select ',pid,' as period_id,''',pname,''' as period_name,sum(a.actual_amount) as total,sum(a.customer_num) as 
					customers_total from (select sum(actual_amount) as actual_amount,customer_num,order_head_id from history_order_head    
					where order_end_time>''',s_time,''' and order_end_time<=''',e_time,''' and ',@sqlcond,' group by order_head_id) as a ');
				END IF;
			END IF;
		UNTIL cur_state
	END REPEAT;
	CLOSE cur;
	prepare execsql from @sqlcmd;
  execute execsql;
END;;
DELIMITER ;
