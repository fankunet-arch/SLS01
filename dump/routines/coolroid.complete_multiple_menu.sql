-- PROCEDURE coolroid.complete_multiple_menu
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`complete_multiple_menu`()
BEGIN
    DECLARE v_count_mode0 INT DEFAULT 0;
    DECLARE v_count_mode1 INT DEFAULT 0;
    DECLARE v_needed_mode0 INT DEFAULT 0;
    DECLARE v_needed_mode1 INT DEFAULT 0;
    DECLARE i INT DEFAULT 0;
    DECLARE v_next_id INT DEFAULT 1;

    
    SELECT COUNT(*) INTO v_count_mode0 FROM menu_item_multiple_setting WHERE menu_mode = 0;
    SELECT COUNT(*) INTO v_count_mode1 FROM menu_item_multiple_setting WHERE menu_mode = 1;

    
    SET v_needed_mode0 = 25 - v_count_mode0;
    SET v_needed_mode1 = 25 - v_count_mode1;

    
    SELECT IFNULL(MAX(menu_id), 0) + 1 INTO v_next_id FROM menu_item_multiple_setting;

    
    IF v_next_id < 1 THEN
        SET v_next_id = 1;
    END IF;

    
    SET i = 0;
    WHILE i < v_needed_mode0 DO
        INSERT INTO menu_item_multiple_setting (menu_id, menu_name1, menu_name2, menu_mode, effect_time, effect_week, effect_date, icon, description, description2, is_enable)
        VALUES (
            v_next_id, 
            CONCAT('Buffet ', v_count_mode0 + i + 1), 
            '', 
            0, 
            '00:00-23:59', 
            127, 
            '', 
            CONCAT('menu_', v_next_id, '.jpg'), 
            '', 
            '', 
            0
        );
        SET i = i + 1;
        SET v_next_id = v_next_id + 1;
    END WHILE;

    
    SET i = 0;
    WHILE i < v_needed_mode1 DO
        INSERT INTO menu_item_multiple_setting (menu_id, menu_name1, menu_name2, menu_mode, effect_time, effect_week, effect_date, icon, description, description2, is_enable)
        VALUES (
            v_next_id, 
            CONCAT('Menu ', v_count_mode1 + i + 1), 
            '', 
            1, 
            '00:00-23:59', 
            127, 
            '', 
            CONCAT('menu_', v_next_id, '.jpg'), 
            '', 
            '', 
            0
        );
        SET i = i + 1;
        SET v_next_id = v_next_id + 1;
    END WHILE;
END;;
DELIMITER ;
