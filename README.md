# 📊 Phân tích hiệu quả kinh doanh sàn thương mại điện tử (SQL Server + Power BI)

> **English summary:** End-to-end analysis of 67,978 completed e-commerce orders (US market, USD) using SQL Server and Power BI. Key findings: late deliveries are associated with ratings about 0.5 points lower in every customer group; faster shipping costs more but does not improve on-time rate or ratings; discounts of 20% or more cut profit per order by about 27% despite higher quantities. Data is synthetic, so findings show associations, not causation.

## 📝 Tóm tắt

Dự án trả lời một câu hỏi: **doanh thu và lợi nhuận của sàn thương mại điện tử đến từ đâu, và đâu là chỗ đang bị bào mòn?**

Tôi phân tích dữ liệu đơn hàng thị trường Mỹ (USD) giai đoạn 2021 đến 2025 bằng **SQL Server** (6 truy vấn, gồm JOIN 3 bảng, CTE và window function) và dựng **dashboard Power BI** 2 trang. Trọng tâm là khía cạnh vận hành: giao hàng, vận chuyển và giảm giá.

**Lưu ý:** dữ liệu là dữ liệu giả lập, nên các phát hiện là mối liên hệ quan sát được, không phải bằng chứng nhân quả.

## 🔍 Phát hiện chính

1. **Giao trễ:** 15,0% đơn giao trễ, và đơn trễ có điểm đánh giá thấp hơn đơn đúng hạn khoảng 0,5 điểm (3,23 so với 3,73), ở mọi nhóm khách và mọi phương thức vận chuyển. Tuy vậy, xóa hết đơn trễ chỉ nâng điểm toàn sàn khoảng 0,07.
2. **Vận chuyển:** Same Day đắt gấp 2,2 lần Economy và nhanh gấp khoảng 9,5 lần, nhưng tỷ lệ trễ (14,4% đến 15,1%) và điểm đánh giá (3,68) không khác nhau giữa 4 phương thức.
3. **Giảm giá:** từ mức giảm 10% đến 20% sang từ 20% trở lên, số lượng mỗi đơn tăng khoảng 40% nhưng lợi nhuận mỗi đơn giảm khoảng 27% (từ 502 xuống 366 USD) và biên lợi nhuận rơi từ 43,0% xuống 27,9%.

**Phát hiện phụ:**
- Doanh thu đi ngang qua 5 năm (chênh khoảng 1,4%) nhưng tháng 11 và 12 chiếm 25,6% doanh thu năm.
- Doanh thu mỗi khách gần như bằng nhau giữa các phân khúc (chênh khoảng 3%), nên nhãn VIP và Premium không phản ánh chi tiêu thật.
- Bốn ngành doanh thu lớn nhất (56,0% doanh thu) có bốn mức biên lợi nhuận thấp nhất, trong đó Electronics chỉ đạt 30,5% so với mức chung 39,7%.

Chi tiết từng insight: [Docs/Insight.pdf](Docs/Insight.pdf)

## 📈 Dashboard

**Trang 1: Tổng quan thương mại** (doanh thu, số đơn, giá trị đơn trung bình, biên lợi nhuận; doanh thu theo tháng, theo phân khúc, theo ngành hàng).

![Dashboard trang 1](img/dashboard_trang1.png)

**Trang 2: Vận hành và giá bán** (tỷ lệ giao trễ, điểm đánh giá theo tình trạng giao hàng, biên lợi nhuận theo mức giảm giá, so sánh phương thức vận chuyển).

![Dashboard trang 2](img/dashboard_trang2.png)

## 🗂️ Dữ liệu

- **Nguồn:** E-Commerce Sales Analytics Dataset
- **Link:** https://www.kaggle.com/datasets/datascikhan/e-commerce-sales-and-customer-analytics?select=dataset_statistics.csv
- **Quy mô:** 138.116 đơn hàng, 7 loại tiền tệ, giai đoạn 2021 đến 2025. Sau khi lọc thị trường Mỹ (USD): 82.600 đơn, trong đó 67.978 đơn Completed.
- **Các bảng trong SQL Server (database `E-commorce`):**

| Bảng | Nội dung | Nguồn file |
|---|---|---|
| `ecommerce_sales_customer` | Bảng chính, mỗi dòng là một đơn hàng | `ecommerce_sales_customer_analytics_150k.csv` |
| `orders` | Chi tiết từng sản phẩm trong đơn | `order_items.csv` |
| `products` | Danh mục sản phẩm, ngành hàng | `product_catalog.csv` |
| `customers` | Thông tin khách hàng | `customer_master.csv` |

## 🎯 Phạm vi và định nghĩa

- **Thị trường: Mỹ (USD).** Mỗi loại tiền ứng với đúng một quốc gia. Tôi không quy đổi tiền tệ vì giá trị đơn trung bình ở cả 7 loại tiền gần như bằng nhau (khoảng 1.230 đến 1.370), cho thấy nhãn tiền tệ trong dữ liệu giả lập chỉ mang tính nhãn, quy đổi theo tỷ giá thật sẽ cho kết quả vô lý.
- **Đơn hợp lệ:**
  - Nhóm vận hành (giao hàng, vận chuyển): `order_status = 'Completed'`, vì giao hàng xảy ra bất kể đã thu tiền hay chưa.
  - Nhóm thương mại (giảm giá, doanh thu, khách hàng, ngành hàng): `Completed` và `payment_status = 'Paid'`, tức là tiền đã thu.
- **Doanh thu** = `net_sales`, đã gồm thuế và phí vận chuyển.
- **Đối chiếu số liệu:** tổng đơn và tổng doanh thu của Q4 và Q5 khớp nhau (61.099 đơn, khoảng 74,97 triệu USD) và khớp với dashboard.
- **Bảng `orders` (order_items) lệch với bảng chính:** khoảng 8,2% số đơn có số lượng và giá trị khác nhau giữa hai nguồn, và tổng doanh thu theo nguồn này là 81,73 triệu USD so với 74,97 triệu USD. Vì vậy phân tích ngành hàng (Q6) chỉ so sánh bằng tỷ trọng và biên lợi nhuận %, không đặt cạnh tổng tiền của các câu khác.
- Bảng `ecommerce_sales_customer` có đơn Cancelled và Returned vẫn mang giá trị `profit` dương, nên mọi phép tính lợi nhuận đều đã lọc đơn hợp lệ.

## ❓ Câu hỏi phân tích

| # | Câu hỏi | Trả lời ngắn | File SQL |
|---|---|---|---|
| 1 | Giao trễ chiếm bao nhiêu % và có làm điểm đánh giá thấp đi không? | 15,0% đơn trễ; điểm 3,23 so với 3,73 (đúng hạn) và 4,02 (sớm) | `SQL/Q1_Don_giao_tre.sql` |
| 2 | Phương thức vận chuyển nào đáng tiền nhất? | Nhanh hơn thì đắt hơn, nhưng tỷ lệ trễ và điểm đánh giá giống nhau ở cả 4 phương thức | `SQL/Q2_Phuong_thuc_van_chuyen.sql` |
| 3 | Giảm giá ở mức nào thì lợi nhuận giảm mạnh? | Từ mức 20% trở lên: biên rơi xuống 27,9%, lợi nhuận mỗi đơn giảm khoảng 27% | `SQL/Q3_Giam_gia_va_loi_nhuan.sql` |
| 4 | Doanh thu biến động thế nào theo tháng? | Đi ngang qua 5 năm; tháng 11 và 12 chiếm 25,6% doanh thu năm | `SQL/Q4_Doanh_thu_theo_thang.sql` |
| 5 | Nhóm khách hàng nào tạo nhiều doanh thu nhất? | Consumer chiếm 55,1% doanh thu vì chiếm 54,7% số khách; chi tiêu mỗi khách gần như bằng nhau | `SQL/Q5_Phan_khuc_khach_hang.sql` |
| 6 | Ngành hàng nào doanh thu cao nhưng lợi nhuận mỏng? | Electronics: 21,3% doanh thu, biên 30,5% (thấp nhất trong 15 ngành) | `SQL/Q6_Nganh_hang.sql` |

## 🧩 Mô hình Power BI

- **Nạp dữ liệu:** bảng chính được lọc `currency = USD` và `order_status = Completed` ngay trong Power Query.
- **Quan hệ (một-nhiều):** `ecommerce_sales_customer[order_id]` → `orders[order_id]`; `products[product_id]` → `orders[product_id]`.
- **Measure DAX:** `Doanh thu`, `So don`, `AOV`, `Loi nhuan`, `Bien LN %`, `% Giao tre`, `Diem danh gia TB`, `Doanh thu items`, `Loi nhuan items`, `Bien LN items %`.
- **Cột tính:** `discount_band` (4 mức giảm giá) viết bằng `SWITCH(TRUE(), ...)`.

## ⚙️ Cách chạy lại dự án

1. Tải dữ liệu từ nguồn ở mục Dữ liệu.
2. Tạo database `E-commorce` trong SQL Server.
3. Tạo 4 bảng theo cấu trúc các CSV rồi nạp dữ liệu vào các bảng nêu trên. **Repo hiện chưa có DDL tạo bảng:** `SQL/E-commorce.sql` đang rỗng, nên bước này chưa thể chạy lại chỉ bằng các tệp SQL trong repo.
4. Chạy lần lượt sáu truy vấn `SQL/Q1_Don_giao_tre.sql` đến `SQL/Q6_Nganh_hang.sql`.
5. Mở `Dashboard/Dashboard.pbix`, vào *Transform data → Data source settings* và đổi nguồn sang SQL Server của bạn.

## 📁 Cấu trúc thư mục

```
├── README.md
├── SQL/            E-commorce.sql (hiện rỗng) và 6 file truy vấn Q1 đến Q6
├── Dashboard/      Dashboard.pbix
├── img/            ảnh chụp 2 trang dashboard
└── Docs/           insights.pdf 
```

## 🛠️ Kỹ năng sử dụng

- **SQL Server:** JOIN nhiều bảng, CTE, window function (`OVER`), `CASE WHEN`, truy vấn con, xử lý chia cho 0 (`NULLIF`), kiểm tra tính nhất quán giữa các bảng.
- **Power BI:** mô hình dữ liệu dạng quan hệ một-nhiều, measure DAX có điều kiện (`CALCULATE`), cột tính, thiết kế dashboard 2 trang có slicer đồng bộ.
- **Phân tích:** định nghĩa chỉ số, đối chiếu số liệu giữa SQL và Power BI, kiểm tra kết quả theo nhiều nhóm để loại trừ yếu tố gây nhiễu, đề xuất thử nghiệm có đối chứng.

## ⚠️ Hạn chế

- Dữ liệu giả lập, chỉ một thị trường (Mỹ). Nhiều so sánh (vùng, kênh bán, phương thức thanh toán) cho kết quả gần như giống nhau nên không đưa vào kết luận.
- Đây là phân tích quan sát: cho thấy mối liên hệ, chưa chứng minh nguyên nhân. Các đề xuất đều ở dạng thử nghiệm cần kiểm chứng.
- Không có dữ liệu về quy trình kho, đơn vị vận chuyển hay chương trình khuyến mãi, nên các giả thuyết về nguyên nhân chưa kiểm chứng được.
- Doanh thu tính theo `net_sales` đã gồm thuế và phí vận chuyển.

