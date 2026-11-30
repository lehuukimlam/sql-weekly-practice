# Tuần 11 — Review

**Kết quả:** khớp 20/20 dòng. Level 56 → 59. Bảng lỗi cú pháp: 0 (tuần thứ hai liên tiếp sạch).

## Làm tốt
- Gộp items theo từng đơn trước rồi mới join, nên không bị nhân đôi (fan-out).
- Dựng lưới cửa hàng × ngày bằng `CROSS JOIN` (đã sửa lỗi thiếu lưới từ tuần 6), Parramatta và các ngày 0 đơn đều có đủ.
- Lọc trong CTE riêng trước khi `LEFT JOIN`, không dính bẫy WHERE sau LEFT JOIN.
- Revenue `0.00`, AOV `NULL` qua `NULLIF`. COALESCE trước window function nên trung bình trượt tính cả ngày 0.
- Frame `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` đúng, join theo `store_id` chứ không theo tên.

## Cần lưu ý
1. `status IN ('Completed','completed')` dễ vỡ, nên dùng `LOWER(status) = 'completed'` và chạy `SELECT DISTINCT status` từ đầu.
2. Hardcode kỳ báo cáo bằng timestamp (lặp lại từ tuần 6). Nên join `ordered_at::date = report_date` với bảng `report_days` có sẵn.
3. `DISTINCT` để dedup thiếu cột `product`, nên lấy đủ cột.
4. Phần thừa: `LEFT JOIN cafe_stores` trong `orders_f`, các `CAST … AS NUMERIC/DATE`, và `COUNT(DISTINCT)` khi đã ở mức một dòng mỗi đơn.

## Quá trình
- Hiểu nhầm đề lúc đầu: dòng hàng bị trùng khác với đơn bị trùng.
- Tự phát hiện vụ chữ hoa `Completed` sau khi so output.
