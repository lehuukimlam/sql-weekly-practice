# Tuần 13 — Báo cáo hiệu suất khách sạn theo tháng

**Bối cảnh:** Một chuỗi khách sạn có 7 khách sạn ở 3 thành phố (Sydney, Melbourne, Brisbane). Team doanh thu cần một báo cáo theo **tháng** cho 2 tháng gần nhất: mỗi khách sạn có bao nhiêu booking hoàn tất, bao nhiêu booking bị huỷ, bán được bao nhiêu phòng, doanh thu bao nhiêu, tỷ lệ huỷ, thị phần doanh thu trong thành phố, và xếp hạng doanh thu trong thành phố.

Database: PostgreSQL. Các bảng dưới đây đã có sẵn, bạn **không cần** tạo bảng hay dùng `generate_series`.

## Schema & dữ liệu

**`hotels`** — `hotel_id` (PK), `hotel_name`, `city`

| hotel_id | hotel_name | city |
|---|---|---|
| 1 | Harbour View | Sydney |
| 2 | Harbour View | Melbourne |
| 3 | Park Lane | Sydney |
| 4 | Riverside | Melbourne |
| 5 | Summit Lodge | Brisbane |
| 6 | Bayview | Brisbane |
| 7 | Bondi Beach | Sydney |

**`hotel_report_months`** — bảng kỳ báo cáo: `month_no` (PK), `month_label`, `month_start`, `month_end` (`month_end` là **ngày cuối cùng, tính trọn cả ngày đó**)

| month_no | month_label | month_start | month_end |
|---|---|---|---|
| 1 | 2026-11 | 2026-11-01 | 2026-11-30 |
| 2 | 2026-12 | 2026-12-01 | 2026-12-31 |

**`hotel_bookings`** — mỗi dòng là 1 booking: `booking_id` (PK), `hotel_id` (FK → hotels), `check_in_at` (TIMESTAMP), `status`, `total_amount` (NUMERIC; **tổng giá trị của cả booking**). Giá trị `status` được đặt trong dấu `...` đúng như đang lưu trong DB.

| booking_id | hotel_id | check_in_at | status | total_amount |
|---|---|---|---|---|
| 5001 | 1 | 2026-10-29 15:00 | `completed` | 300.00 |
| 5002 | 1 | 2026-11-05 14:00 | `completed` | 600.00 |
| 5003 | 1 | 2026-11-12 15:00 | `cancelled` | 300.00 |
| 5004 | 1 | 2026-11-20 14:00 | `no_show` | 280.00 |
| 5005 | 1 | 2026-11-30 22:45 | ` completed` | 400.00 |
| 5006 | 1 | 2026-12-04 14:00 | `COMPLETED` | 520.00 |
| 5007 | 1 | 2026-12-15 14:00 | `cancelled ` | 260.00 |
| 5008 | 1 | 2026-12-22 14:00 | `completed` | 380.00 |
| 5009 | 2 | 2026-11-03 14:00 | `completed` | 500.00 |
| 5010 | 2 | 2026-11-09 14:00 | `no_show` | 300.00 |
| 5011 | 2 | 2026-11-17 14:00 | `completed ` | 550.00 |
| 5012 | 2 | 2026-11-26 14:00 | `CANCELLED` | 400.00 |
| 5013 | 2 | 2026-12-08 14:00 | `completed` | 650.00 |
| 5014 | 2 | 2026-12-19 14:00 | `Completed` | 350.00 |
| 5015 | 3 | 2026-11-07 14:00 | `completed` | 350.00 |
| 5016 | 3 | 2026-11-23 14:00 | `Cancelled` | 150.00 |
| 5017 | 3 | 2026-12-02 14:00 | `cancelled` | 220.00 |
| 5018 | 3 | 2026-12-11 14:00 | `no_show` | 180.00 |
| 5019 | 3 | 2026-12-28 14:00 | `CANCELLED` | 240.00 |
| 5020 | 4 | 2026-10-30 14:00 | `completed` | 400.00 |
| 5021 | 4 | 2026-11-11 14:00 | `Completed` | 620.00 |
| 5022 | 4 | 2026-11-19 14:00 | `completed` | 380.00 |
| 5023 | 4 | 2027-01-02 14:00 | `completed` | 500.00 |
| 5024 | 5 | 2026-11-30 23:50 | `Cancelled` | 750.00 |
| 5025 | 5 | 2026-12-06 14:00 | `completed` | 500.00 |
| 5026 | 5 | 2026-12-17 14:00 | `completed` | 500.00 |
| 5027 | 6 | 2026-12-13 14:00 | ` completed` | 420.00 |
| 5028 | 6 | 2026-12-26 14:00 | `cancelled` | 200.00 |
| 5029 | 7 | 2026-11-13 14:00 | `Cancelled` | 260.00 |
| 5030 | 7 | 2026-12-09 14:00 | `Completed` | 560.00 |
| 5031 | 7 | 2026-12-21 14:00 | `completed` | 340.00 |
| 5032 | 7 | 2026-12-30 14:00 | `cancelled` | 150.00 |

**`hotel_booking_rooms`** — mỗi dòng là 1 phòng được đặt trong booking: `room_line_id` (PK), `booking_id` (FK → hotel_bookings), `room_type`, `room_amount` (NUMERIC). Một booking có thể có nhiều phòng.

| room_line_id | booking_id | room_type | room_amount |
|---|---|---|---|
| 1 | 5001 | Standard | 300.00 |
| 2 | 5002 | Suite | 300.00 |
| 3 | 5002 | Suite | 300.00 |
| 4 | 5003 | Standard | 300.00 |
| 5 | 5004 | Standard | 280.00 |
| 6 | 5005 | Deluxe | 400.00 |
| 7 | 5006 | Deluxe | 260.00 |
| 8 | 5006 | Deluxe | 260.00 |
| 9 | 5007 | Standard | 260.00 |
| 10 | 5008 | Standard | 190.00 |
| 11 | 5008 | Standard | 190.00 |
| 12 | 5009 | Deluxe | 250.00 |
| 13 | 5009 | Deluxe | 250.00 |
| 14 | 5010 | Standard | 300.00 |
| 15 | 5011 | Suite | 550.00 |
| 16 | 5012 | Deluxe | 400.00 |
| 17 | 5013 | Suite | 650.00 |
| 18 | 5014 | Standard | 350.00 |
| 19 | 5015 | Deluxe | 350.00 |
| 20 | 5016 | Standard | 150.00 |
| 21 | 5017 | Standard | 220.00 |
| 22 | 5018 | Standard | 180.00 |
| 23 | 5019 | Standard | 240.00 |
| 24 | 5020 | Deluxe | 400.00 |
| 25 | 5021 | Suite | 310.00 |
| 26 | 5021 | Suite | 310.00 |
| 27 | 5022 | Standard | 380.00 |
| 28 | 5023 | Deluxe | 500.00 |
| 29 | 5024 | Suite | 375.00 |
| 30 | 5024 | Suite | 375.00 |
| 31 | 5025 | Deluxe | 250.00 |
| 32 | 5025 | Deluxe | 250.00 |
| 33 | 5026 | Deluxe | 250.00 |
| 34 | 5026 | Deluxe | 250.00 |
| 35 | 5027 | Deluxe | 210.00 |
| 36 | 5027 | Deluxe | 210.00 |
| 37 | 5028 | Standard | 200.00 |
| 38 | 5029 | Standard | 260.00 |
| 39 | 5030 | Suite | 280.00 |
| 40 | 5030 | Suite | 280.00 |
| 41 | 5031 | Standard | 340.00 |
| 42 | 5032 | Standard | 150.00 |

## Đề bài

Viết **một câu query** trả về báo cáo theo từng **khách sạn × tháng** cho 2 tháng trong bảng `hotel_report_months`. Một booking thuộc tháng nào dựa vào `check_in_at` nằm trong khoảng từ đầu ngày `month_start` đến hết ngày `month_end`.

**Các cột output (đúng thứ tự):**

| Cột | Ý nghĩa |
|---|---|
| `hotel_id` | id khách sạn |
| `hotel_name` | tên khách sạn |
| `city` | thành phố |
| `month_label` | tháng báo cáo (từ `hotel_report_months`) |
| `completed_bookings` | số booking **hoàn tất** (completed) của khách sạn trong tháng |
| `cancelled_bookings` | số booking **bị huỷ** (cancelled) của khách sạn trong tháng |
| `rooms_sold` | tổng số phòng thuộc các booking **hoàn tất** |
| `revenue` | tổng `total_amount` của các booking **hoàn tất**, làm tròn 2 chữ số thập phân |
| `cancellation_rate_pct` | `cancelled_bookings / (completed_bookings + cancelled_bookings) × 100`, làm tròn **1** chữ số thập phân |
| `city_revenue_share_pct` | `revenue` của khách sạn / tổng `revenue` của **tất cả khách sạn trong cùng thành phố, cùng tháng** × 100, làm tròn **1** chữ số thập phân |
| `city_revenue_rank` | xếp hạng khách sạn theo `revenue` **giảm dần**, trong **cùng thành phố, cùng tháng** |

**Quy tắc:**
- Booking `no_show` **không** được tính vào bất kỳ chỉ số nào.
- Mọi khách sạn phải xuất hiện ở **cả 2 tháng** (tổng 14 dòng), kể cả khi khách sạn không có booking nào trong tháng. Khi đó `completed_bookings = 0`, `cancelled_bookings = 0`, `rooms_sold = 0`, `revenue = 0.00` (**không phải NULL**).
- `cancellation_rate_pct` là **NULL** nếu `completed_bookings + cancelled_bookings = 0`.
- `city_revenue_share_pct` là **NULL** nếu tổng `revenue` của thành phố trong tháng đó bằng 0.
- `city_revenue_rank`: nếu hai khách sạn bằng `revenue` thì **cùng hạng**, và hạng kế tiếp **không bị nhảy số** (ví dụ 1, 1, 2). Khách sạn có `revenue = 0` vẫn được xếp hạng.
- Sắp xếp theo `month_label`, rồi `city` (A → Z), rồi `city_revenue_rank`, rồi `hotel_id` tăng dần.

## Kết quả mong đợi (14 dòng)

| hotel_id | hotel_name | city | month_label | completed_bookings | cancelled_bookings | rooms_sold | revenue | cancellation_rate_pct | city_revenue_share_pct | city_revenue_rank |
|---|---|---|---|---|---|---|---|---|---|---|
| 5 | Summit Lodge | Brisbane | 2026-11 | 0 | 1 | 0 | 0.00 | 100.0 | NULL | 1 |
| 6 | Bayview | Brisbane | 2026-11 | 0 | 0 | 0 | 0.00 | NULL | NULL | 1 |
| 2 | Harbour View | Melbourne | 2026-11 | 2 | 1 | 3 | 1050.00 | 33.3 | 51.2 | 1 |
| 4 | Riverside | Melbourne | 2026-11 | 2 | 0 | 3 | 1000.00 | 0.0 | 48.8 | 2 |
| 1 | Harbour View | Sydney | 2026-11 | 2 | 1 | 3 | 1000.00 | 33.3 | 74.1 | 1 |
| 3 | Park Lane | Sydney | 2026-11 | 1 | 1 | 1 | 350.00 | 50.0 | 25.9 | 2 |
| 7 | Bondi Beach | Sydney | 2026-11 | 0 | 1 | 0 | 0.00 | 100.0 | 0.0 | 3 |
| 5 | Summit Lodge | Brisbane | 2026-12 | 2 | 0 | 4 | 1000.00 | 0.0 | 70.4 | 1 |
| 6 | Bayview | Brisbane | 2026-12 | 1 | 1 | 2 | 420.00 | 50.0 | 29.6 | 2 |
| 2 | Harbour View | Melbourne | 2026-12 | 2 | 0 | 2 | 1000.00 | 0.0 | 100.0 | 1 |
| 4 | Riverside | Melbourne | 2026-12 | 0 | 0 | 0 | 0.00 | NULL | 0.0 | 2 |
| 1 | Harbour View | Sydney | 2026-12 | 2 | 1 | 4 | 900.00 | 33.3 | 50.0 | 1 |
| 7 | Bondi Beach | Sydney | 2026-12 | 2 | 1 | 3 | 900.00 | 33.3 | 50.0 | 1 |
| 3 | Park Lane | Sydney | 2026-12 | 0 | 2 | 0 | 0.00 | 100.0 | 0.0 | 2 |

Gửi query của bạn, mình chạy trên DB và trả về kết quả thô. Khi nào xong gõ **FINAL** để mình review nhé.
