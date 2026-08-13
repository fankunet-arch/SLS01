-- PROCEDURE coolroid.c_department_sales
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`c_department_sales`(IN `s_time` datetime,IN `e_time` datetime)
BEGIN
    SELECT
        print_class_id,
        print_class_name,
        ROUND(SUM(actual_price), 2)
    FROM
        history_order_detail
    LEFT JOIN 
				history_order_head ON history_order_head.order_head_id = history_order_detail.order_head_id 
        AND history_order_head.check_id = history_order_detail.check_id
    LEFT JOIN
        menu_item ON history_order_detail.menu_item_id = menu_item.item_id
    LEFT JOIN
        print_class ON menu_item.print_class = print_class.print_class_id
    WHERE
        history_order_detail.menu_item_id > 0
        AND is_return_item = 0
        AND history_order_head.order_end_time >= s_time
        AND history_order_head.order_end_time <= e_time
        
    GROUP BY
        print_class_id;
END;;
DELIMITER ;
