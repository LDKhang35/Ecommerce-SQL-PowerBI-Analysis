-- Câu 2: Phương thức vận chuyển nào đáng tiền nhất (phí ship, tốc độ, độ tin cậy) ?
--  Phạm vi: Đơn vị tiền tệ 'USD'
USE [E-commorce]
GO
SELECT  e_c.shipping_method, -- Phương thức vận chuyển
	COUNT(*) AS total_orders, -- Tổng số đơn mỗi phương thức vận chuyển
	ROUND(AVG(e_c.shipping_cost), 2) AS avg_ship_cost, -- Phí ship trung bình / đơn
	ROUND(100.0 * SUM(e_c.shipping_cost) / SUM(e_c.net_sales), 2) AS ship_pct_of_sales, -- phí ship chiếm bao nhiêu % giá trị đơn
    ROUND(AVG(e_c.delivery_days * 1.0), 2) AS avg_delivery_days, -- Số ngày thực tế trung bình (tốc độ)
	ROUND(100.0 * SUM(CASE WHEN e_c.delivery_status = 'Delayed' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_delayed -- Đếm đơn trễ 
FROM ecommerce_sales_customer AS e_c
WHERE e_c.order_status = 'Completed' AND e_c.currency = 'USD' -- điều kiện là đơn đó đã hoàn tất và dùng tiền 'USD'
GROUP BY e_c.shipping_method  -- nhóm theo phương thức vận chuyển
ORDER BY avg_ship_cost DESC  -- sắp xếp từ cao xuống thấp
