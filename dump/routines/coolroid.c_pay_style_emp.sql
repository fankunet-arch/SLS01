-- PROCEDURE coolroid.c_pay_style_emp
-- definer: root@%
-- sql_mode: (空)
-- charset: utf8 / utf8_general_ci / utf8_general_ci

DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `coolroid`.`c_pay_style_emp`(IN `s_time` datetime,IN `e_time` datetime,IN `i_emp_id` int)
BEGIN
	select tender_media_name AS Tender,ifnull(total,0) AS total FROM
(select tender_media_id,round(sum(total),2) as total from payment  WHERE 
	employee_id=i_emp_id AND payment_time>=s_time AND payment_time<e_time 
	group by tender_media_id) 
	as a right outer join tender_media on tender_media.tender_media_id=a.tender_media_id;
END;;
DELIMITER ;
