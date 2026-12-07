# Tuần 12 — Báo cáo giao hàng theo tuần tài chính của các kho (depot)

**Bối cảnh:** Công ty logistics có 5 kho (depot) trên toàn nước Úc. Team vận hành muốn một báo cáo theo **tuần tài chính (fiscal week)** cho 4 tuần gần nhất: mỗi kho giao thành công bao nhiêu shipment, bao nhiêu parcel, thu được bao nhiêu phí vận chuyển, và doanh thu tăng/giảm bao nhiêu % so với tuần trước.

Database: PostgreSQL. Các bảng dưới đây đã có sẵn, bạn **không cần** tạo bảng hay dùng `generate_series`.

## Schema & dữ liệu

**`depots`** — `depot_id` (PK), `depot_name`, `state`

| depot_id | depot_name | state |
|---|---|---|
| 1 | Central | NSW |
| 2 | Central | VIC |
| 3 | Airport | QLD |
| 4 | Northgate | NSW |
| 5 | Harbour | WA |

**`fiscal_weeks`** — bảng kỳ báo cáo: `week_no` (PK), `week_label`, `week_start`, `week_end` (`week_end` là **ngày cuối cùng, tính trọn cả ngày đó**)

| week_no | week_label | week_start | week_end |
|---|---|---|---|
| 1 | FW45 | 2026-11-04 | 2026-11-10 |
| 2 | FW46 | 2026-11-11 | 2026-11-17 |
| 3 | FW47 | 2026-11-18 | 2026-11-24 |
| 4 | FW48 | 2026-11-25 | 2026-12-01 |

**`shipments`** — `shipment_id` (PK), `depot_id` (FK → depots), `shipped_at` (TIMESTAMP), `status`, `shipping_fee` (NUMERIC; **mỗi shipment có đúng 1 khoản phí**). Giá trị `status` được đặt trong dấu `...` đúng như đang lưu trong DB.

| shipment_id | depot_id | shipped_at | status | shipping_fee |
|---|---|---|---|---|
| 101 | 1 | 2026-11-03 16:00 | `delivered` | 20.00 |
| 102 | 1 | 2026-11-04 09:00 | `delivered` | 25.00 |
| 103 | 1 | 2026-11-06 14:30 | `Delivered` | 30.00 |
| 104 | 1 | 2026-11-10 23:15 | ` delivered` | 18.00 |
| 105 | 1 | 2026-11-12 10:00 | `failed` | 22.00 |
| 106 | 1 | 2026-11-13 08:00 | `delivered` | 40.00 |
| 107 | 1 | 2026-11-19 11:00 | `DELIVERED` | 35.00 |
| 108 | 1 | 2026-11-26 09:30 | `delivered` | 28.00 |
| 109 | 1 | 2026-12-01 22:00 | `delivered ` | 15.00 |
| 110 | 2 | 2026-11-05 10:00 | `delivered` | 50.00 |
| 111 | 2 | 2026-11-08 12:00 | `returned` | 45.00 |
| 112 | 2 | 2026-11-11 00:00 | `delivered` | 32.00 |
| 113 | 2 | 2026-11-14 15:00 | `Delivered` | 27.50 |
| 114 | 2 | 2026-11-18 09:00 | `delivered` | 60.00 |
| 115 | 2 | 2026-11-24 23:59 | `delivered` | 21.00 |
| 116 | 2 | 2026-11-25 08:00 | `delivered` | 19.00 |
| 117 | 3 | 2026-11-09 13:00 | `delivered` | 44.00 |
| 118 | 3 | 2026-11-16 10:00 | `delivered` | 38.00 |
| 119 | 3 | 2026-11-17 17:00 | `Delivered` | 12.00 |
| 120 | 3 | 2026-11-21 09:00 | `failed` | 33.00 |
| 121 | 3 | 2026-11-27 16:00 | `delivered` | 55.00 |
| 122 | 3 | 2026-12-02 08:00 | `delivered` | 30.00 |
| 123 | 4 | 2026-11-20 10:00 | `delivered` | 24.00 |
| 124 | 4 | 2026-11-22 10:00 | `Delivered` | 26.00 |
| 125 | 4 | 2026-11-29 10:00 | ` DELIVERED` | 36.00 |
| 126 | 5 | 2026-11-07 10:00 | `failed` | 70.00 |
| 127 | 5 | 2026-12-03 10:00 | `delivered` | 20.00 |
| 128 | 5 | 2026-11-02 10:00 | `delivered` | 20.00 |

**`parcels`** — mỗi dòng là 1 kiện hàng vật lý: `parcel_id` (PK), `shipment_id` (FK → shipments). Một shipment có thể có nhiều parcel.

| parcel_id | shipment_id |
|---|---|
| 1 | 101 |
| 2 | 102 |
| 3 | 102 |
| 4 | 103 |
| 5 | 104 |
| 6 | 104 |
| 7 | 104 |
| 8 | 105 |
| 9 | 105 |
| 10 | 106 |
| 11 | 106 |
| 12 | 107 |
| 13 | 108 |
| 14 | 108 |
| 15 | 109 |
| 16 | 110 |
| 17 | 110 |
| 18 | 111 |
| 19 | 112 |
| 20 | 112 |
| 21 | 112 |
| 22 | 113 |
| 23 | 115 |
| 24 | 115 |
| 25 | 116 |
| 26 | 117 |
| 27 | 117 |
| 28 | 118 |
| 29 | 119 |
| 30 | 120 |
| 31 | 121 |
| 32 | 121 |
| 33 | 121 |
| 34 | 122 |
| 35 | 123 |
| 36 | 123 |
| 37 | 124 |
| 38 | 125 |
| 39 | 125 |
| 40 | 126 |
| 41 | 127 |
| 42 | 128 |

## Đề bài

Viết **một câu query** trả về báo cáo theo từng **kho × tuần tài chính** cho 4 tuần trong bảng `fiscal_weeks`, chỉ tính các shipment **giao thành công (delivered)**. Một shipment thuộc tuần nào dựa vào `shipped_at` nằm trong khoảng từ đầu ngày `week_start` đến hết ngày `week_end`.

**Các cột output (đúng thứ tự):**

| Cột | Ý nghĩa |
|---|---|
| `depot_id` | id kho |
| `depot_name` | tên kho |
| `state` | bang |
| `week_label` | nhãn tuần (từ `fiscal_weeks`) |
| `week_start` | ngày bắt đầu tuần |
| `shipments` | số shipment delivered của kho trong tuần |
| `parcels` | tổng số parcel thuộc các shipment đó |
| `revenue` | tổng `shipping_fee` của các shipment đó, làm tròn 2 chữ số thập phân |
| `wow_change_pct` | % thay đổi `revenue` so với **tuần liền trước của cùng kho**: `(revenue − revenue_tuần_trước) / revenue_tuần_trước × 100`, làm tròn **1** chữ số thập phân |

**Quy tắc:**
- Mọi kho phải xuất hiện ở **cả 4 tuần** (tổng 20 dòng), kể cả khi kho không có shipment nào. Khi đó `shipments = 0`, `parcels = 0`, `revenue = 0.00` (**không phải NULL**).
- `wow_change_pct` là **NULL** nếu không có tuần trước (tuần đầu tiên) hoặc nếu `revenue` tuần trước bằng 0.
- Sắp xếp theo `depot_id`, rồi `week_start` tăng dần.

## Kết quả mong đợi (20 dòng)

| depot_id | depot_name | state | week_label | week_start | shipments | parcels | revenue | wow_change_pct |
|---|---|---|---|---|---|---|---|---|
| 1 | Central | NSW | FW45 | 2026-11-04 | 3 | 6 | 73.00 | NULL |
| 1 | Central | NSW | FW46 | 2026-11-11 | 1 | 2 | 40.00 | -45.2 |
| 1 | Central | NSW | FW47 | 2026-11-18 | 1 | 1 | 35.00 | -12.5 |
| 1 | Central | NSW | FW48 | 2026-11-25 | 2 | 3 | 43.00 | 22.9 |
| 2 | Central | VIC | FW45 | 2026-11-04 | 1 | 2 | 50.00 | NULL |
| 2 | Central | VIC | FW46 | 2026-11-11 | 2 | 4 | 59.50 | 19.0 |
| 2 | Central | VIC | FW47 | 2026-11-18 | 2 | 2 | 81.00 | 36.1 |
| 2 | Central | VIC | FW48 | 2026-11-25 | 1 | 1 | 19.00 | -76.5 |
| 3 | Airport | QLD | FW45 | 2026-11-04 | 1 | 2 | 44.00 | NULL |
| 3 | Airport | QLD | FW46 | 2026-11-11 | 2 | 2 | 50.00 | 13.6 |
| 3 | Airport | QLD | FW47 | 2026-11-18 | 0 | 0 | 0.00 | -100.0 |
| 3 | Airport | QLD | FW48 | 2026-11-25 | 1 | 3 | 55.00 | NULL |
| 4 | Northgate | NSW | FW45 | 2026-11-04 | 0 | 0 | 0.00 | NULL |
| 4 | Northgate | NSW | FW46 | 2026-11-11 | 0 | 0 | 0.00 | NULL |
| 4 | Northgate | NSW | FW47 | 2026-11-18 | 2 | 3 | 50.00 | NULL |
| 4 | Northgate | NSW | FW48 | 2026-11-25 | 1 | 2 | 36.00 | -28.0 |
| 5 | Harbour | WA | FW45 | 2026-11-04 | 0 | 0 | 0.00 | NULL |
| 5 | Harbour | WA | FW46 | 2026-11-11 | 0 | 0 | 0.00 | NULL |
| 5 | Harbour | WA | FW47 | 2026-11-18 | 0 | 0 | 0.00 | NULL |
| 5 | Harbour | WA | FW48 | 2026-11-25 | 0 | 0 | 0.00 | NULL |

Gửi query của bạn, mình chạy trên DB và trả về kết quả thô. Khi nào xong gõ **FINAL** để mình review nhé.
