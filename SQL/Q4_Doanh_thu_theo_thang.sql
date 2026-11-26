-- Q4: Doanh thu biến động thế nào theo tháng (mùa vụ, tháng bất thường)
-- Phạm vi: Đơn vị tiền tệ USD
USE [E-commorce]
GO
SELECT YEAR(order_date) AS year_profit, MONTH(order_date) AS month_profit, 
COUNT(*) AS total_orders,  -- đếm số lượng đơn
ROUND(SUM(net_sales), 0) AS sum_revenue, -- doanh thu thang  = tong net_sales
ROUND(AVG(net_sales), 0) AS avg_order_value -- gia tri trung binh moi don
FROM ecommerce_sales_customer
WHERE order_status = 'Completed' AND payment_status = 'Paid' AND currency = 'USD'
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY year_profit ASC, month_profit 