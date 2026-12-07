# Tuần 12 — Review

**Kết quả:** khớp 20/20 dòng. Level 59 → 61. Bảng lỗi cú pháp: 0 (tuần sạch thứ 3 liên tiếp).

## Làm tốt
- Dùng `fiscal_weeks` thay vì hardcode ngày (sửa lỗi lặp từ tuần 6 và 11).
- Lưới depot × tuần bằng `CROSS JOIN`, điều kiện lọc trong `ON` nên đủ 20 dòng.
- `LOWER(TRIM(status))` xử lý đúng mọi biến thể chữ hoa/thường và khoảng trắng.
- `< week_end + INTERVAL '1 day'` bắt trọn ngày cuối (shipments 104, 109, 115).
- Gom parcel về cấp shipment trước khi join, tránh fan-out.
- `revenue = 0.00` khi không có shipment; `wow_change_pct = NULL` khi tuần trước bằng 0.

## Cần lưu ý
1. 2 bản đầu dùng `status = 'delivered'` (phân biệt hoa/thường) và `< week_end` (exclusive), nên mất 8 shipment mà không báo lỗi. Cách tránh: chạy `SELECT DISTINCT status` trước và đọc kỹ "tính trọn ngày"; dùng `LOWER(TRIM())` và `< week_end + INTERVAL '1 day'`.
2. `LAG(revenue)` lặp 4 lần trong `CASE`. Cách gọn hơn: tính `prev_rev` trong một CTE rồi dùng `ROUND((revenue - prev_rev) * 100.0 / NULLIF(prev_rev, 0), 1)`, bỏ `CASE`.
3. `CAST` thừa trên cột `DATE` vốn đã là `DATE`; `COUNT(DISTINCT)` thừa khi grain đã là một dòng mỗi khoá; `week_no` được chọn nhưng không xuất hiện trong output cuối.
