-- PROCEDURE coolroid.move_check
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`move_check`(IN table_from INT,IN check_from INT,IN table_dest INT,OUT rcode INT)
top:BEGIN
	declare dest_rows,from_rows,lp,check_row,customer_old,customer_dest,order_id,order_old,check_num,ismake1,ismake2 INT;
	declare des_table_name varchar(10);
	DECLARE CONTINUE HANDLER FOR SQLSTATE 'HY000' set rcode=-3;
	DECLARE EXIT HANDLER FOR SQLSTATE '23000' rollback;
	select count(*) into dest_rows FROM order_head where table_id=table_dest;
	IF dest_rows>29 THEN
		set rcode=-1;
		leave top;
	END IF;
	START TRANSACTION;
		set lp=0;
		set rcode=-4;
		select order_head_id,check_number,table_name,is_make into order_id,check_num,des_table_name,ismake1 from order_head where table_id=table_dest group by table_id;
		select order_head_id,is_make into order_old,ismake1 from order_head where table_id=table_from group by table_id;
		select count(*) into from_rows from order_head where table_id=table_from;
		select customer_num into customer_dest from order_head where table_id=table_dest limit 1;
		IF from_rows=1 THEN
			select customer_num into customer_old from order_head where table_id=table_from limit 1;
			set customer_dest=customer_dest+customer_old;
		END IF;
		IF ISNULL(ismake1) OR ismake1=0 OR ISNULL(ismake2) OR ismake2=0 THEN
			SET ismake1=0;
		END IF;
		loop_label:LOOP
			set lp=lp+1;
			select count(*) into check_row FROM order_head where table_id=table_dest and check_id=lp;
			IF lp>30 THEN
				leave loop_label;
			END IF;
			IF check_row=0 THEN
				update order_head SET table_id=table_dest,check_id=lp,order_head_id=order_id,check_number=check_num,table_name=des_table_name where table_id=table_from and check_id=check_from;
				update order_detail SET check_id=lp,order_head_id=order_id where check_id=check_from and order_head_id=order_old;
				leave loop_label;
			END IF;
		END LOOP;
	  UPDATE payment SET order_head_id=order_id WHERE order_head_id=order_old;
		update order_head set customer_num=customer_dest,is_make=ismake1 where table_id=table_dest;
		CALL flush_order(order_old,table_from);
	COMMIT;
	set rcode=0;
END;;
DELIMITER ;
