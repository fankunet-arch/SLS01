-- PROCEDURE coolroid.show_item_material_2
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`show_item_material_2`()
BEGIN
SELECT item_material.item_id as '菜品ID',item_name1 AS '菜品名称',
GROUP_CONCAT(material_name,':',(round(item_material.num,2)+'')) as '物品'
from item_material,material,menu_item
where 1=1 and item_material.material_id = material.material_id
and menu_item.item_id = item_material.item_id
GROUP BY item_material.item_id
ORDER BY item_material.item_id;
END;;
DELIMITER ;
