# Tuần 11 — Doanh thu theo ngày & trung bình trượt 3 ngày của chuỗi cà phê

Load bảng: `psql -d practice -f setup.sql`

## Bối cảnh

Chuỗi cà phê "Bean There" có 4 cửa hàng. Quản lý vận hành muốn một báo cáo **mỗi cửa hàng × mỗi ngày** trong tuần 16–20/11/2026. Báo cáo gồm số đơn, doanh thu, giá trị trung bình mỗi đơn, và **doanh thu trung bình trượt 3 ngày** để thấy xu hướng mà không bị nhiễu theo từng ngày.

## Schema và dữ liệu

Xem đầy đủ dữ liệu trong `setup.sql`. Render every table's rows from setup.sql as markdown tables here: cafe_stores(store_id, store_name, city); report_days(report_date) (bảng phụ, đã tạo sẵn); cafe_orders(order_id, store_id, ordered_at, status, is_test); cafe_order_items(order_id, line_no, product, qty, unit_price) — bảng này **không có khóa chính**.

## Quy tắc (checklist)

1. **Đơn hợp lệ** = đơn đã hoàn thành **và** không phải đơn test.
   - Cột `status` lấy từ 2 hệ thống POS nên chữ hoa/thường không đồng nhất. Mọi cách viết của "completed" đều tính.
   - Đơn `cancelled` và đơn `is_test` = true không tính.
2. **Ngày của đơn** = phần ngày của `ordered_at`. Chỉ tính các ngày có trong `report_days`, đơn ngoài kỳ bỏ qua.
3. Một dòng hàng bị lặp, tức trùng hoàn toàn `order_id` + `line_no` (và các cột còn lại), là lỗi đồng bộ POS. Mỗi dòng như vậy chỉ tính **1 lần**.
4. **Giá trị đơn** = `SUM(qty * unit_price)` của các dòng hàng trong đơn.
5. **Mỗi cửa hàng phải có đủ 5 dòng (1 dòng/ngày)**, kể cả ngày hay cửa hàng không có đơn hợp lệ nào. Cửa hàng được xác định bằng `store_id` (có 2 cửa hàng trùng tên).

**Cột output, đúng thứ tự:**

- `store_id`, `store_name`, `city`, `report_date`
- `orders`: số đơn hợp lệ trong ngày. `0` nếu không có.
- `revenue`: tổng giá trị các đơn hợp lệ trong ngày, làm tròn 2 chữ số. `0.00` nếu không có đơn.
- `avg_order_value`: `revenue / orders`, làm tròn 2 chữ số. **`NULL`** nếu `orders = 0` (không phải 0).
- `rolling_3d_revenue`: trung bình `revenue` của ngày hiện tại và tối đa 2 ngày liền trước **của cùng cửa hàng**, chỉ tính trong kỳ báo cáo, làm tròn 2 chữ số.
  - Ngày không có doanh thu tính là `0.00`.
  - Ngày đầu kỳ chỉ có 1 ngày để tính trung bình, ngày thứ hai có 2 ngày.

**Sắp xếp:** `store_id`, `report_date` tăng dần.

### Expected output (20 dòng)

| store_id | store_name | city | report_date | orders | revenue | avg_order_value | rolling_3d_revenue |
| ---: | --- | --- | --- | ---: | ---: | ---: | ---: |
| 1 | George St | Sydney | 2026-11-16 | 2 | 20.00 | 10.00 | 20.00 |
| 1 | George St | Sydney | 2026-11-17 | 1 | 15.00 | 15.00 | 17.50 |
| 1 | George St | Sydney | 2026-11-18 | 0 | 0.00 | NULL | 11.67 |
| 1 | George St | Sydney | 2026-11-19 | 1 | 6.50 | 6.50 | 7.17 |
| 1 | George St | Sydney | 2026-11-20 | 1 | 9.50 | 9.50 | 5.33 |
| 2 | Bourke St | Melbourne | 2026-11-16 | 1 | 16.50 | 16.50 | 16.50 |
| 2 | Bourke St | Melbourne | 2026-11-17 | 2 | 20.00 | 10.00 | 18.25 |
| 2 | Bourke St | Melbourne | 2026-11-18 | 0 | 0.00 | NULL | 12.17 |
| 2 | Bourke St | Melbourne | 2026-11-19 | 0 | 0.00 | NULL | 6.67 |
| 2 | Bourke St | Melbourne | 2026-11-20 | 1 | 17.00 | 17.00 | 5.67 |
| 3 | George St | Brisbane | 2026-11-16 | 1 | 20.00 | 20.00 | 20.00 |
| 3 | George St | Brisbane | 2026-11-17 | 0 | 0.00 | NULL | 10.00 |
| 3 | George St | Brisbane | 2026-11-18 | 2 | 21.50 | 10.75 | 13.83 |
| 3 | George St | Brisbane | 2026-11-19 | 0 | 0.00 | NULL | 7.17 |
| 3 | George St | Brisbane | 2026-11-20 | 0 | 0.00 | NULL | 7.17 |
| 4 | Parramatta | Sydney | 2026-11-16 | 0 | 0.00 | NULL | 0.00 |
| 4 | Parramatta | Sydney | 2026-11-17 | 0 | 0.00 | NULL | 0.00 |
| 4 | Parramatta | Sydney | 2026-11-18 | 0 | 0.00 | NULL | 0.00 |
| 4 | Parramatta | Sydney | 2026-11-19 | 0 | 0.00 | NULL | 0.00 |
| 4 | Parramatta | Sydney | 2026-11-20 | 0 | 0.00 | NULL | 0.00 |
