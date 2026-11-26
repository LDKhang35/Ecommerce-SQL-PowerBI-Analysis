USE [E-commorce]
GO  
-- Q3: Giảm giá ở mức nào thì lợi nhuận bắt đầu giảm? Giảm giá nhiều có bán được nhiều hơn không?
-- Phạm vi: USD, đơn đã hoàn tất
WITH discount_orders AS (
    SELECT
        order_id,
        quantity,
        net_sales,
        profit,
        -- tính % giảm giá của từng đơn (NULLIF tránh lỗi chia cho 0 nếu gross_sales = 0)
        discount_amount * 1.0 / NULLIF(gross_sales, 0) AS discount_pct,
        -- chia mức giảm giá thành các nhóm; số đứng đầu giúp sắp xếp đúng thứ tự
        CASE
            WHEN discount_amount * 1.0 / NULLIF(gross_sales, 0) < 0.05 THEN '1. Duoi 5%'
            WHEN discount_amount * 1.0 / NULLIF(gross_sales, 0) < 0.10 THEN '2. 5% - 10%'
            WHEN discount_amount * 1.0 / NULLIF(gross_sales, 0) < 0.20 THEN '3. 10% - 20%'
            ELSE '4. Tu 20% tro len'
        END AS discount_band
    FROM ecommerce_sales_customer
    WHERE currency = 'USD'                 -- chỉ lấy thị trường USD
      AND order_status = 'Completed' 
      AND payment_status = 'Paid'
)
SELECT
    discount_band,                                              -- nhóm mức giảm giá
    COUNT(*) AS total_orders,                                   -- số đơn của nhóm (để biết nhóm đủ lớn hay không)
    ROUND(AVG(quantity * 1.0), 2) AS avg_quantity,              -- số lượng trung bình mỗi đơn: giảm giá có bán được nhiều hơn không
    ROUND(AVG(profit), 2) AS avg_profit_per_order,              -- lợi nhuận trung bình mỗi đơn: có còn lời không
    ROUND(SUM(profit) * 100.0 / SUM(net_sales), 2) AS profit_margin_pct  -- biên lợi nhuận của cả nhóm (%)
FROM discount_orders
GROUP BY discount_band                                          -- gom theo nhóm giảm giá để so sánh các nhóm
ORDER BY discount_band;                                         -- sắp từ giảm ít đến giảm nhiều