-- Q6: Ngành hàng nào có doanh thu cao nhưng lợi nhuận mỏng?
-- Nguồn chỉ số: orders (order_items), ở cấp dòng sản phẩm; kết quả doanh thu/lợi nhuận
-- phản ánh nguồn này và không đối chiếu trực tiếp với tổng từ bảng đơn hàng chính.
-- Phạm vi thương mại: Completed + Paid, USD (theo định nghĩa trong README).
USE [E-commorce]
GO
SELECT p.product_category, 
		SUM(o.quantity) AS total_quantity,
		ROUND(SUM(o.net_sales), 0) AS total_sales, 
		ROUND(SUM(o.profit), 0) AS total_profits,
		ROUND(SUM(o.profit) * 100.0 / SUM(o.net_sales), 2) AS profit_pct
FROM orders AS o
INNER JOIN products AS p ON p.product_id = o.product_id
INNER JOIN ecommerce_sales_customer AS ec ON o.order_id = ec.order_id
WHERE ec.order_status = 'Completed' AND ec.payment_status = 'Paid' AND ec.currency = 'USD'
GROUP BY p.product_category
ORDER BY profit_pct DESC
