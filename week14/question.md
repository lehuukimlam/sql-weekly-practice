# Tuần 14 — Khách mới và khách quay lại theo kênh thu hút × tháng

**Bối cảnh:** Một shop online bán đồ gia dụng. Khách đăng ký qua 4 kênh thu hút (Organic Search, Paid Social, Email, Referral). Team marketing muốn biết, theo **kênh thu hút × tháng**, có bao nhiêu khách **mới**, bao nhiêu khách **quay lại**, cùng số đơn, số sản phẩm bán ra và doanh thu, để xem kênh nào giữ chân khách tốt hơn.

Database: PostgreSQL. Các bảng dưới đây đã có sẵn, bạn **không cần** tạo bảng hay dùng `generate_series`.

## Schema & dữ liệu

**`shop_channels`** — `channel_id` (PK), `channel_name`

```
 channel_id |  channel_name
------------+----------------
          1 | Organic Search
          2 | Paid Social
          3 | Email
          4 | Referral
```

**`shop_report_months`** — bảng kỳ báo cáo: `month_no` (PK), `month_label`, `month_start`, `month_end` (`month_end` là **ngày cuối cùng, tính trọn cả ngày đó**)

```
 month_no | month_label | month_start | month_end
----------+-------------+-------------+------------
        1 | 2026-11     | 2026-11-01  | 2026-11-30
        2 | 2026-12     | 2026-12-01  | 2026-12-31
```

**`shop_customers`** — mỗi dòng là 1 khách: `customer_id` (PK), `channel_id` (FK → shop_channels, kênh mà khách đăng ký), `signup_at`

```
 customer_id | channel_id |      signup_at
-------------+------------+---------------------
         101 |          1 | 2026-08-14 09:12:00
         102 |          1 | 2026-10-02 18:40:00
         103 |          1 | 2026-11-03 12:05:00
         104 |          2 | 2026-09-20 20:15:00
         105 |          2 | 2026-11-10 08:30:00
         106 |          2 | 2026-11-21 22:10:00
         107 |          3 | 2026-07-05 10:00:00
         108 |          3 | 2026-11-15 16:45:00
         109 |          3 | 2026-12-01 11:20:00
         110 |          4 | 2026-10-28 14:00:00
         111 |          4 | 2026-12-06 19:35:00
         112 |          1 | 2026-12-12 13:50:00
```

**`shop_orders`** — mỗi dòng là 1 đơn: `order_id` (PK), `customer_id` (FK → shop_customers), `ordered_at` (TIMESTAMP), `status`, `order_amount` (NUMERIC; **tổng giá trị của cả đơn**). Bảng có cả đơn **trước** kỳ báo cáo (từ tháng 8–10) và đơn **sau** kỳ báo cáo (tháng 1/2027). Giá trị `status` được đặt trong dấu `` `...` `` đúng như đang lưu trong DB.

```
 order_id | customer_id |     ordered_at      | status        | order_amount
----------+-------------+---------------------+---------------+-------------
     9001 |         101 | 2026-09-02 10:15:00 | `completed`   |      120.00
     9002 |         101 | 2026-11-06 19:22:00 | `completed`   |       80.00
     9003 |         101 | 2026-12-03 21:05:00 | ` Completed`  |       95.00
     9004 |         102 | 2026-10-05 13:40:00 | `cancelled`   |       60.00
     9005 |         102 | 2026-11-12 17:30:00 | `completed`   |      150.00
     9006 |         102 | 2026-11-27 20:10:00 | `completed`   |       45.00
     9007 |         103 | 2026-11-04 09:55:00 | `CANCELLED`   |       70.00
     9008 |         103 | 2026-11-18 18:05:00 | `completed `  |      110.00
     9009 |         103 | 2026-12-09 12:44:00 | `completed`   |       65.00
     9010 |         104 | 2026-10-22 15:18:00 | `COMPLETED`   |      200.00
     9011 |         104 | 2026-11-09 11:02:00 | `completed`   |      130.00
     9012 |         104 | 2026-12-14 16:37:00 | `cancelled`   |       90.00
     9013 |         105 | 2026-11-11 10:26:00 | `completed`   |       75.00
     9014 |         105 | 2026-12-30 23:40:00 | `Completed`   |       85.00
     9015 |         106 | 2026-11-22 14:50:00 | `cancelled `  |       55.00
     9016 |         106 | 2026-12-05 19:15:00 | ` completed`  |      140.00
     9017 |         107 | 2026-08-19 08:45:00 | `completed`   |       90.00
     9018 |         107 | 2026-11-30 23:15:00 | `completed`   |      100.00
     9019 |         108 | 2026-11-16 20:30:00 | `completed`   |       50.00
     9020 |         108 | 2026-11-29 13:12:00 | `COMPLETED `  |       40.00
     9021 |         109 | 2026-12-02 17:08:00 | `completed`   |      180.00
     9022 |         109 | 2026-12-19 21:50:00 | `completed`   |       60.00
     9023 |         110 | 2026-11-02 12:33:00 | `cancelled`   |      100.00
     9024 |         110 | 2026-12-11 18:27:00 | `Cancelled`   |       80.00
     9025 |         111 | 2026-12-07 15:41:00 | `completed`   |      120.00
     9026 |         112 | 2026-12-13 10:19:00 | `completed`   |       70.00
     9027 |         112 | 2027-01-02 09:05:00 | `completed`   |       55.00
     9028 |         101 | 2026-12-28 22:14:00 | `cancelled`   |       30.00
     9029 |         107 | 2026-12-21 11:36:00 | ` completed ` |       45.00
```

**`shop_order_items`** — mỗi dòng là 1 dòng sản phẩm trong đơn: `item_id` (PK), `order_id` (FK → shop_orders), `product`, `qty` (số lượng), `line_amount`. Một đơn có thể có nhiều dòng. Tổng `line_amount` của một đơn luôn bằng `order_amount` của đơn đó.

```
 item_id | order_id | product | qty | line_amount
---------+----------+---------+-----+-------------
       1 |     9001 | Kettle  |   1 |      120.00
       2 |     9002 | Mug     |   2 |       40.00
       3 |     9002 | Mug     |   2 |       40.00
       4 |     9003 | Pan     |   1 |       95.00
       5 |     9004 | Mug     |   3 |       60.00
       6 |     9005 | Blender |   1 |      150.00
       7 |     9006 | Mug     |   1 |       20.00
       8 |     9006 | Plate   |   1 |       25.00
       9 |     9007 | Kettle  |   1 |       70.00
      10 |     9008 | Pan     |   2 |      110.00
      11 |     9009 | Mug     |   1 |       20.00
      12 |     9009 | Plate   |   1 |       25.00
      13 |     9009 | Bowl    |   1 |       20.00
      14 |     9010 | Blender |   1 |      150.00
      15 |     9010 | Kettle  |   1 |       50.00
      16 |     9011 | Pan     |   1 |       80.00
      17 |     9011 | Pan     |   1 |       50.00
      18 |     9012 | Blender |   1 |       90.00
      19 |     9013 | Mug     |   3 |       75.00
      20 |     9014 | Kettle  |   1 |       85.00
      21 |     9015 | Plate   |   2 |       55.00
      22 |     9016 | Blender |   1 |      140.00
      23 |     9017 | Pan     |   1 |       90.00
      24 |     9018 | Kettle  |   1 |       60.00
      25 |     9018 | Mug     |   2 |       40.00
      26 |     9019 | Bowl    |   2 |       50.00
      27 |     9020 | Mug     |   2 |       40.00
      28 |     9021 | Blender |   1 |      150.00
      29 |     9021 | Plate   |   1 |       30.00
      30 |     9022 | Mug     |   3 |       60.00
      31 |     9023 | Kettle  |   1 |      100.00
      32 |     9024 | Pan     |   1 |       80.00
      33 |     9025 | Pan     |   1 |       70.00
      34 |     9025 | Bowl    |   2 |       50.00
      35 |     9026 | Mug     |   2 |       40.00
      36 |     9026 | Bowl    |   1 |       30.00
      37 |     9027 | Plate   |   2 |       55.00
      38 |     9028 | Mug     |   1 |       30.00
      39 |     9029 | Bowl    |   1 |       20.00
      40 |     9029 | Mug     |   1 |       25.00
```

## Đề bài

Viết **một câu query** trả về báo cáo theo từng **kênh thu hút × tháng** cho 2 tháng trong bảng `shop_report_months`.

**Định nghĩa:**
- Chỉ tính các đơn **hoàn tất** (completed). Đơn bị huỷ không được tính vào bất kỳ chỉ số nào, kể cả khi xác định đơn đầu tiên của khách.
- **Đơn hoàn tất đầu tiên** của một khách là đơn completed sớm nhất của khách đó trong **toàn bộ lịch sử** (kể cả trước kỳ báo cáo).
- Một đơn thuộc tháng nào dựa vào `ordered_at` nằm trong khoảng từ đầu ngày `month_start` đến hết ngày `month_end`.
- Trong một tháng, khách có ít nhất 1 đơn completed trong tháng đó được gọi là:
  - **khách mới**: nếu đơn completed đầu tiên của khách rơi vào **chính tháng đó**;
  - **khách quay lại**: nếu đơn completed đầu tiên của khách nằm **trước** tháng đó.
- Khách được tính theo **kênh mà khách đăng ký** (`shop_customers.channel_id`).

**Các cột output (đúng thứ tự):**

| Cột | Ý nghĩa |
|---|---|
| `channel_id` | id kênh |
| `channel_name` | tên kênh |
| `month_label` | tháng báo cáo (từ `shop_report_months`) |
| `new_customers` | số khách mới của kênh trong tháng |
| `returning_customers` | số khách quay lại của kênh trong tháng |
| `completed_orders` | số đơn completed của khách thuộc kênh, đặt trong tháng |
| `units_sold` | tổng `qty` của các dòng sản phẩm thuộc các đơn completed đó |
| `revenue` | tổng `order_amount` của các đơn completed đó, làm tròn 2 chữ số thập phân |
| `returning_share_pct` | `returning_customers / (new_customers + returning_customers) × 100`, làm tròn **1** chữ số thập phân |
| `revenue_rank` | xếp hạng kênh theo `revenue` **giảm dần**, trong **cùng tháng** |

**Quy tắc:**
- Mỗi khách chỉ được đếm **một lần** trong một tháng, dù khách có nhiều đơn completed trong tháng đó.
- Mọi kênh phải xuất hiện ở **cả 2 tháng** (tổng 8 dòng), kể cả khi kênh không có đơn completed nào trong tháng. Khi đó `new_customers = 0`, `returning_customers = 0`, `completed_orders = 0`, `units_sold = 0`, `revenue = 0.00` (**không phải NULL**).
- `returning_share_pct` là **NULL** nếu `new_customers + returning_customers = 0`.
- `revenue_rank`: nếu hai kênh bằng `revenue` thì **cùng hạng**, và hạng kế tiếp **không bị nhảy số** (ví dụ 1, 1, 2). Kênh có `revenue = 0` vẫn được xếp hạng.
- Sắp xếp theo `month_label`, rồi `revenue_rank`, rồi `channel_id` tăng dần.

## Kết quả mong đợi (8 dòng)

```
 channel_id |  channel_name  | month_label | new_customers | returning_customers | completed_orders | units_sold | revenue | returning_share_pct | revenue_rank
------------+----------------+-------------+---------------+---------------------+------------------+------------+---------+---------------------+--------------
          1 | Organic Search | 2026-11     |             2 |                   1 |                4 |          9 |  385.00 |                33.3 |            1
          2 | Paid Social    | 2026-11     |             1 |                   1 |                2 |          5 |  205.00 |                50.0 |            2
          3 | Email          | 2026-11     |             1 |                   1 |                3 |          7 |  190.00 |                50.0 |            3
          4 | Referral       | 2026-11     |             0 |                   0 |                0 |          0 |    0.00 |                     |            4
          3 | Email          | 2026-12     |             1 |                   1 |                3 |          7 |  285.00 |                50.0 |            1
          1 | Organic Search | 2026-12     |             1 |                   2 |                3 |          7 |  230.00 |                66.7 |            2
          2 | Paid Social    | 2026-12     |             1 |                   1 |                2 |          2 |  225.00 |                50.0 |            3
          4 | Referral       | 2026-12     |             1 |                   0 |                1 |          3 |  120.00 |                 0.0 |            4
```

Gửi query của bạn, mình chạy trên DB và trả về kết quả thô. Khi nào xong gõ **FINAL** để mình review nhé.
