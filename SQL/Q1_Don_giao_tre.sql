-- Q1: Giao trễ chiếm bao nhiêu % và có làm điểm đánh giá thấp đi không ?
-- Phạm vi: Đơn vị tiền tệ USD, chỉ đơn 'Completed'
USE [E-commorce]
GO
SELECT e_c.delivery_status, COUNT(*) AS total_orders, 
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_orders,  -- % đơn của nhóm trên tổng đơn (100.0 để tránh chia số nguyên bị làm tròn về 0)
    ROUND(AVG(e_c.customer_rating * 1.0), 2) AS avg_rating   -- điểm đánh giá trung bình (nhân 1.0 để AVG không bị cắt phần thập phân nếu cột là số nguyên)
FROM ecommerce_sales_customer AS e_c
WHERE e_c.order_status = 'Completed' AND e_c.currency = 'USD' -- lọc đơn Completed ở thị trường USD; nhóm vận hành không yêu cầu Paid
GROUP BY e_c.delivery_status  -- nhóm theo trạng thái giao hàng
ORDER BY avg_rating DESC
