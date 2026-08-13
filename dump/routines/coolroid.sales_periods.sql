-- PROCEDURE coolroid.sales_periods
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`sales_periods`(IN `s_time` datetime,IN `e_time` datetime,IN `s_rvcid` int,IN `e_rvcid` int,IN `s_number` int,IN `e_number` int)
BEGIN
	DECLARE  cur_state,line INT default 0;
	DECLARE pid INT;
	DECLARE pname varchar(30);
	DECLARE pstime,petime TIME;
	DECLARE sqlcmd,execsql varchar(5000);
	DECLARE sqlcond varchar(300);
	DECLARE cur CURSOR FOR SELECT period_id,period_name,start_time,end_time FROM periods where period_id>=s_number and period_id<=e_number;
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
				IF LINE=1 THEN
					set @sqlcmd=concat('select ',pid,' as period_id,''',pname,''' as period_name,sum(a.should_amount) as total,sum(a.customer_num) as customers_total,round(sum(a.should_amount)/sum(a.customer_num),2) as customer_avg,sum(a.checks_total) as checks_total,round(sum(a.should_amount)/sum(a.checks_total),2) as table_avg,count(a.order_head_id) as tables_total,round(sum(a.should_amount)/count(a.order_head_id),2) as table_avg from (select        
																																				sum(should_amount) as should_amount,customer_num,count(order_head_id) as checks_total,order_head_id from history_order_head    
						where order_end_time>=''',s_time,''' and order_end_time<=''',e_time,''' and rvc_center_id>=',s_rvcid,' and rvc_center_id<=',e_rvcid,' and ',@sqlcond,' group by order_head_id) as a ');
				ELSE
					set @sqlcmd=concat(@sqlcmd,'union select ',pid,' as period_id,''',pname,''' as period_name,sum(a.should_amount) as total,sum(a.customer_num) as customers_total,round(sum(a.should_amount)/sum(a.customer_num),2) as customer_avg,sum(a.checks_total) as checks_total,round(sum(a.should_amount)/sum(a.checks_total),2) as table_avg,count(a.order_head_id) as tables_total,round(sum(a.should_amount)/count(a.order_head_id),2) as table_avg from (select        
																																				sum(should_amount) as should_amount,customer_num,count(order_head_id) as checks_total,order_head_id  from history_order_head    
						where order_end_time>=''',s_time,''' and order_end_time<=''',e_time,''' and rvc_center_id>=',s_rvcid,' and rvc_center_id<=',e_rvcid,' and ',@sqlcond,' group by order_head_id) as a ');
				END IF;
			END IF;
		UNTIL cur_state
	END REPEAT;
	CLOSE cur;
	prepare execsql from @sqlcmd;
  execute execsql;
END;;
DELIMITER ;
