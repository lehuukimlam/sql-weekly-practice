# Tuần 13 — Review

**Kết quả:** 14/14 dòng khớp đáp án. Level 61 → 63 (đã vào vùng mục tiêu 60–65). Bảng lỗi cú pháp: 0 (tuần sạch thứ 4 liên tiếp).

## Làm tốt
- Né cả 9 bẫy.
- Group theo `hotel_id` nên 2 "Harbour View" không bị gộp.
- Lưới hotel × month giữ đủ dòng trống (Bayview T11, Riverside T12).
- `LOWER(TRIM())` và `< month_end + INTERVAL '1 day'` bắt trọn ngày cuối (5005, 5024).
- Đếm phòng ở cấp booking trước khi join, tránh fan-out.
- `CASE` có điều kiện loại `no_show` khỏi mẫu số `cancellation_rate_pct`.
- `NULLIF(SUM(revenue) OVER (PARTITION BY city, month_label), 0)` đúng thị phần theo thành phố; Brisbane T11 ra NULL.
- `DENSE_RANK` đúng "không nhảy số".
- Đã sửa lỗi tuần 12 (không còn `CASE` lặp window).

## Cần lưu ý
1. `SELECT DISTINCT` trên bảng có PK không xoá được gì; mỗi dòng đã là duy nhất theo khoá chính.
2. `LEFT JOIN hotels` trong `bookings_full_info` không cần thiết; lưới `hotel_month_grid` đã mang `hotel_name` và `city`.
3. `CASE WHEN … THEN 1 ELSE 0 END` với `SUM` có thể viết thành `COUNT(*) FILTER (WHERE …)` trong Postgres, hoặc `COUNTIF` trong BigQuery.
