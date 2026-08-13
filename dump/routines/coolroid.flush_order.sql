-- PROCEDURE coolroid.flush_order
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`flush_order`(IN head_id INT,IN tableid INT)
BEGIN
	declare rows INT default -1;
	SELECT count(*) into rows FROM order_detail WHERE order_head_id=head_id;
	IF rows=0 THEN
        INSERT INTO history_order_detail select * from order_detail WHERE order_head_id=head_id AND is_return_item=1;
        DELETE FROM order_detail WHERE order_head_id=head_id AND is_return_item=1;
		DELETE FROM order_head WHERE order_head_id=head_id;
        DELETE FROM customer_order WHERE order_head_id=head_id;
		UPDATE tables SET table_status=1 WHERE table_id= tableid;
		UPDATE pre_order SET order_head_id=NULL WHERE order_head_id=head_id;
	END IF;
END;;
DELIMITER ;
