-- PROCEDURE coolroid.update_should_amount
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`update_should_amount`()
BEGIN
	DECLARE tax_included INT DEFAULT 0;
	DECLARE tmp_actual DOUBLE DEFAULT 0;
	DECLARE tmp_headid,tmp_checkid,no_more_items INT DEFAULT 0;
	DECLARE cur CURSOR FOR select order_head_id,check_id,sum(actual_price)-sum(product_price) FROM history_order_detail where menu_item_id=-4 and is_return_item=0 GROUP BY order_head_id,check_id;
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET no_more_items=1; 
  
	OPEN cur;
	FETCH cur INTO tmp_headid,tmp_checkid,tmp_actual;
	while no_more_items < 1 do             
			update history_order_head set actual_amount = tmp_actual where order_head_id=tmp_headid AND check_id=tmp_checkid;			
			FETCH cur INTO tmp_headid,tmp_checkid,tmp_actual;
	end while; 
	CLOSE cur;

	SELECT tax_type into tax_included from tax_primary WHERE tax_id=-1;
	UPDATE history_order_head SET tips_amount=0 WHERE tips_amount is NULL;
	UPDATE history_order_head SET tax_amount=0 WHERE tax_amount is NULL;
	IF tax_included=1 THEN
		UPDATE history_order_head SET should_amount = original_amount+service_amount+discount_amount+tips_amount;
	ELSE
		UPDATE history_order_head SET should_amount = original_amount+service_amount+discount_amount+tax_amount+tips_amount;
	END IF;
END;;
DELIMITER ;
