-- PROCEDURE coolroid.c_pay_style
-- definer: root@localhost
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `coolroid`.`c_pay_style`(IN `s_time` datetime,IN `e_time` datetime,IN `s_device_id` int,IN `e_device_id` int)
BEGIN
	select tender_media_name AS Tender,ifnull(total,0) AS total FROM
(select tender_media_id,round(sum(total),2) as total from payment  WHERE 
	pos_device_id>=s_device_id AND pos_device_id<=e_device_id AND payment_time>=s_time AND payment_time<e_time 
	group by tender_media_id) 
	as a right outer join tender_media on tender_media.tender_media_id=a.tender_media_id;
END;;
DELIMITER ;
