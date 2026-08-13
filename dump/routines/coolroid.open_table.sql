-- PROCEDURE coolroid.open_table
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`open_table`(IN in_table_id int)
BEGIN
	DECLARE tmp_price,tmp_quantity FLOAT DEFAULT 0;
	DECLARE tmp_actual_price DOUBLE DEFAULT 0;
	DECLARE tmp_item_id,cur_state,cus_num,head_id,employee_id,device_id INT DEFAULT 0;
	DECLARE tmp_unit varchar(10);
	DECLARE tmp_name,employee_name varchar(30);
	DECLARE cur CURSOR FOR SELECT menu_item_id,menu_item_name,quantity,price,unit FROM order_detail_default;
	DECLARE CONTINUE HANDLER FOR NOT FOUND set cur_state=1;
	SELECT order_head_id,customer_num,open_employee_id,open_employee_name,pos_device_id INTO 
		head_id,cus_num,employee_id,employee_name,device_id FROM order_head WHERE table_id =in_table_id  limit 1;
	OPEN cur;
	REPEAT
		FETCH cur INTO tmp_item_id,tmp_name,tmp_quantity,tmp_price,tmp_unit;
		IF cur_state=0 THEN
			IF tmp_quantity<0 THEN
				SET tmp_quantity=cus_num;
			END IF;
			SET tmp_actual_price=tmp_quantity*tmp_price;
			INSERT INTO order_detail(order_head_id,menu_item_id,menu_item_name,product_price,unit,actual_price,quantity,order_time,check_id,order_employee_id,order_employee_name,pos_device_id)
			VALUES(head_id ,tmp_item_id,tmp_name,tmp_price,tmp_unit,tmp_actual_price,tmp_quantity,NOW(),1,employee_id,employee_name,device_id);
		END IF;
		UNTIL cur_state
	END REPEAT;
	CLOSE cur;
END;;
DELIMITER ;
