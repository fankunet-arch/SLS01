-- PROCEDURE coolroid.join_table_1
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`join_table_1`(IN table_from INT,IN table_dest INT,OUT rcode INT)
top:BEGIN
	declare from_rows,dest_rows,rows,cur_state,check_itr,order_id,order_old,ismake1,ismake2 INT;
	declare payed_amount,total_amount DOUBLE;
	DECLARE cur CURSOR FOR SELECT check_id FROM order_head where table_id=table_from;
	DECLARE CONTINUE HANDLER FOR NOT FOUND set cur_state=-1 ;
	DECLARE CONTINUE HANDLER FOR SQLSTATE 'HY000' set rcode=-3;
	DECLARE EXIT HANDLER FOR SQLSTATE '23000' rollback;
	select count(*) into dest_rows FROM order_head where table_id=table_dest;
	select count(*) into from_rows FROM order_head where table_id=table_from;
	IF dest_rows*from_rows=0 THEN
		set rcode=-2;
		leave top;
	END IF;
START TRANSACTION;
	select sum(customer_num) into rows FROM (select distinct table_id,customer_num from order_head where table_id in(table_from,table_dest) order by table_id) AS tableone;
	set rcode=-4;
	select order_head_id,is_make into order_id,ismake1 from order_head where table_id=table_dest group by table_id;
	select order_head_id,is_make into order_old,ismake2 from order_head where table_id=table_from group by table_id;
	select sum(actual_amount),sum(should_amount) into payed_amount,total_amount from order_head where table_id =table_from;
	IF ISNULL(ismake1) OR ismake1=0 OR ISNULL(ismake2) OR ismake2=0 THEN
			SET ismake1=0;
	END IF;
	OPEN cur;
	REPEAT
		FETCH cur into check_itr;
				update order_detail SET check_id=1,order_head_id=order_id where check_id=check_itr and order_head_id=order_old;
		UNTIL cur_state=-1
	END REPEAT;
	UPDATE payment SET order_head_id=order_id WHERE order_head_id=order_old;
	DELETE FROM order_head  where table_id=table_from;
	CLOSE cur;
	update order_head SET customer_num=rows,is_make=ismake1 where table_id=table_dest;
	update order_head SET actual_amount=actual_amount+payed_amount,should_amount=should_amount+total_amount where table_id=table_dest AND check_id=1;
	UPDATE tables SET table_status=1 WHERE table_id=table_from;
	COMMIT;
	set rcode=0;
END;;
DELIMITER ;
