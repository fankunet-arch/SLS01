-- PROCEDURE coolroid.show_item_material
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`show_item_material`(IN `param_str` varchar(200))
BEGIN
SELECT item_material.item_id as '菜品ID',item_name1 AS '菜品名称',
GROUP_CONCAT(material_name,':',(round(item_material.num,2)+''),material.material_unit) as '物品'
from item_material,material,menu_item
where 1=1 and item_material.material_id = material.material_id
and menu_item.item_id = item_material.item_id
and (menu_item.item_name1 like CONCAT('%',param_str,'%')
or material_name like CONCAT('%',param_str,'%')
or item_material.material_id like CONCAT('%',param_str,'%')
or item_material.item_id like CONCAT('%',param_str,'%'))
GROUP BY item_material.item_id
ORDER BY item_material.item_id;
END;;
DELIMITER ;
