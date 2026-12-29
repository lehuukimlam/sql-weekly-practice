# Tuần 15 — Chuỗi tuần active liên tiếp dài nhất

Bài nhỏ chỉ luyện logic chuỗi liên tiếp. Bảng `streak_active_weeks` đã là danh sách tuần active sẵn, mỗi dòng là một khách trong một tuần.

Database: PostgreSQL. Hai bảng đã có sẵn.

**`streak_customers`** — mỗi dòng là 1 khách

```
 customer_id | customer_name
-------------+---------------
           1 | An
           2 | Binh
           3 | Chi
           4 | Dung
           5 | Em
```

**`streak_active_weeks`** — mỗi dòng là 1 tuần active của 1 khách. Khách Em không có dòng nào.

```
 customer_id | week_no
-------------+---------
           1 |       1
           1 |       2
           1 |       3
           1 |       5
           1 |       6
           2 |       2
           2 |       3
           2 |       4
           2 |       5
           3 |       1
           3 |       3
           3 |       5
           3 |       6
           4 |       1
           4 |       2
           4 |       4
           4 |       5
```

## Đề bài

Viết một query trả về một dòng cho mỗi khách trong `streak_customers`.

- Một chuỗi liên tiếp là các `week_no` của cùng một khách liền nhau, không bị tuần thiếu xen vào.
- `longest_streak` là số tuần của chuỗi dài nhất.
- Nếu có nhiều chuỗi cùng độ dài dài nhất, lấy chuỗi bắt đầu sớm hơn.
- `streak_start` và `streak_end` là `week_no` đầu và cuối của chuỗi được chọn.
- Khách không có tuần active nào vẫn phải xuất hiện: `longest_streak = 0`, `streak_start` và `streak_end` là NULL.
- Sắp xếp theo `customer_id` tăng dần.

Cột output đúng thứ tự: `customer_id`, `customer_name`, `longest_streak`, `streak_start`, `streak_end`.

## Kết quả mong đợi (5 dòng)

```
 customer_id | customer_name | longest_streak | streak_start | streak_end
-------------+---------------+----------------+--------------+------------
           1 | An            |              3 |            1 |          3
           2 | Binh          |              4 |            2 |          5
           3 | Chi           |              2 |            5 |          6
           4 | Dung          |              2 |            1 |          2
           5 | Em            |              0 |         NULL |       NULL
```
