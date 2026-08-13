-- PROCEDURE coolroid.cut_items
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`cut_items`(IN comp INT,IN tableid INT)
BEGIN
	DECLARE tmp_service,tmp_org,tmp_discount DOUBLE DEFAULT 0;
	DECLARE cid,cur_state,tax_included INT DEFAULT 0;
	DECLARE cur CURSOR FOR SELECT check_id FROM order_head where order_head_id=comp;
	DECLARE CONTINUE HANDLER FOR NOT FOUND set cur_state=1;	
	OPEN cur;
	REPEAT
		FETCH cur INTO cid;
		IF cur_state=0 THEN
			SELECT COALESCE( SUM(actual_price),0) into tmp_service from order_detail where order_head_id=comp and check_id=cid and menu_item_id=-1 and is_return_item=0; 
			SELECT COALESCE( SUM(actual_price),0) into tmp_org from order_detail where order_head_id=comp and check_id=cid and menu_item_id>0 and is_return_item=0;
			SELECT COALESCE( SUM(actual_price),0) into tmp_discount from order_detail where order_head_id=comp and check_id=cid and menu_item_id=-2 and is_return_item=0; 
			UPDATE order_head SET service_amount=tmp_service,original_amount=tmp_org,discount_amount=tmp_discount,order_end_time=IF(order_end_time IS NULL, NOW(),order_end_time),edit_time=IF(edit_time IS NULL, NULL,NOW())
			,should_amount=original_amount+service_amount+discount_amount+tax_amount+tips_amount where order_head_id=comp and check_id=cid; 
			
			SELECT tax_type into tax_included from tax_primary WHERE tax_id=-1;
			IF tax_included=1 THEN
				UPDATE order_head SET should_amount = original_amount+service_amount+discount_amount+tips_amount where order_head_id=comp and check_id=cid;
			ELSE
				UPDATE order_head SET should_amount = original_amount+service_amount+discount_amount+tax_amount+tips_amount where order_head_id=comp and check_id=cid;
			END IF;
		END IF;
		UNTIL cur_state
	END REPEAT;
	CLOSE cur;
	UPDATE order_head SET table_id=raw_talbe,raw_talbe=0 WHERE raw_talbe>0 AND order_head_id=comp;
	INSERT INTO history_order_head select * from order_head where order_head_id=comp;
	DELETE FROM order_head where order_head_id=comp;
	INSERT INTO history_order_detail select * from order_detail where order_head_id=comp;
	DELETE FROM order_detail where order_head_id=comp;
	UPDATE tables SET table_status=0 WHERE table_id= tableid;
END;;
DELIMITER ;
