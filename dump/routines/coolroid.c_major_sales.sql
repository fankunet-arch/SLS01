-- PROCEDURE coolroid.c_major_sales
-- definer: root@%
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `coolroid`.`c_major_sales`(IN `s_time` datetime,IN `e_time` datetime)
BEGIN
    SELECT
        major_group_id,
        major_group_name,
        ROUND(SUM(actual_price), 2),
        ROUND(SUM(quantity))
    FROM
        history_order_detail
	LEFT JOIN 
			history_order_head ON history_order_head.order_head_id = history_order_detail.order_head_id 
			AND history_order_head.check_id = history_order_detail.check_id
    LEFT JOIN
            menu_item ON history_order_detail.menu_item_id = menu_item.item_id
    LEFT JOIN
            major_group ON menu_item.major_group = major_group.major_group_id
    WHERE
            history_order_detail.menu_item_id > 0
            AND is_return_item = 0
            AND history_order_head.order_end_time >= s_time
            AND history_order_head.order_end_time <= e_time
    GROUP BY
       major_group_id;
END;;
DELIMITER ;
