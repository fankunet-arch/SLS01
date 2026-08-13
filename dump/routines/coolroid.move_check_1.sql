-- PROCEDURE coolroid.move_check_1
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`move_check_1`(IN table_from INT,IN check_from INT,IN table_dest INT,OUT rcode INT)
top:BEGIN
	declare customer_old,customer_dest,order_id,order_old,ismake1,ismake2 INT;
	declare payed_old,payed_dest DOUBLE;
	DECLARE CONTINUE HANDLER FOR SQLSTATE 'HY000' set rcode=-3;
	DECLARE EXIT HANDLER FOR SQLSTATE '23000' rollback;
	START TRANSACTION;
		set rcode=-4;
		select order_head_id,customer_num,is_make into order_id,customer_dest,ismake1 from order_head where table_id=table_dest group by table_id;
		select order_head_id,customer_num,is_make into order_old,customer_old,ismake2 from order_head where table_id=table_from group by table_id;

		IF ISNULL(ismake1) OR ismake1=0 OR ISNULL(ismake2) OR ismake2=0 THEN
			SET ismake1=0;
		END IF;
		set customer_dest=customer_dest+customer_old;
		select actual_amount into payed_old from order_head where table_id =table_from and check_id=check_from;
		DELETE FROM order_head  where table_id=table_from and check_id=check_from;
		update order_detail SET check_id=1,order_head_id=order_id where check_id=check_from and order_head_id=order_old;
		UPDATE payment SET order_head_id=order_id WHERE order_head_id=order_old;
		update order_head set customer_num=customer_dest,is_make=ismake1 where table_id=table_dest;
	  update order_head set actual_amount=actual_amount+payed_old where table_id=table_dest and check_id=1;
		CALL flush_order(order_old,table_from);
	COMMIT;
	set rcode=0;
END;;
DELIMITER ;
