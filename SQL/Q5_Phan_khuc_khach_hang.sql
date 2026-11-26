-- Q5: Nhóm khách hàng nào tạo nhiều doanh thu nhất?
-- Khách hàng giá trị cao được đo bằng net_sales
-- Phạm vi: USD
USE [E-commorce]
GO
SELECT COUNT(DISTINCT customer_id) AS count_customers, 
    customer_segment AS segment, 
    ROUND(SUM(net_sales),0) AS total_sales, 
    COUNT(DISTINCT order_id) AS total_orders,
	ROUND(SUM(net_sales) * 100.0 /
        (SELECT SUM(net_sales)
         FROM ecommerce_sales_customer
         WHERE order_status = 'Completed'
           AND payment_status = 'Paid'
           AND currency = 'USD'), 2) AS pct_sales,
    ROUND(SUM(net_sales) / COUNT(DISTINCT customer_id), 0) AS sales_per_customer
FROM ecommerce_sales_customer
WHERE order_status = 'Completed' AND payment_status = 'Paid' AND currency = 'USD'
GROUP BY customer_segment
ORDER BY total_sales DESC, total_orders DESC