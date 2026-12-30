# Tuần 15 extra 2 — Ngày của đơn kế tiếp

Bài nhỏ luyện `LEAD`. Đây là bài thêm, không thay bài tuần 15.

Database: PostgreSQL. Hai bảng đã có sẵn.

**`lead_customers`** — mỗi dòng là 1 khách

```
 customer_id | customer_name
-------------+---------------
           1 | An
           2 | Binh
           3 | Chi
           4 | Dung
```

**`lead_orders`** — mỗi dòng là 1 đơn. Dung có hai đơn cùng ngày 2026-12-05.

```
 order_id | customer_id | order_day  | amount
----------+-------------+------------+--------
      101 |           1 | 2026-12-01 |  20.00
      102 |           1 | 2026-12-04 |  15.00
      103 |           1 | 2026-12-06 |  30.00
      201 |           2 | 2026-12-02 |  18.00
      202 |           2 | 2026-12-09 |  22.00
      301 |           3 | 2026-12-03 |  12.00
      401 |           4 | 2026-12-05 |  25.00
      402 |           4 | 2026-12-05 |  10.00
      403 |           4 | 2026-12-08 |  16.00
```

## Đề bài

Viết một query trả về một dòng cho mỗi đơn trong `lead_orders`.

- `next_order_day` là `order_day` của đơn kế tiếp của **cùng khách**.
- Thứ tự đơn của một khách là `order_day` tăng dần. Nếu cùng ngày, đơn có `order_id` nhỏ hơn đứng trước.
- `days_to_next` là số ngày từ `order_day` đến `next_order_day`.
- Đơn cuối cùng của mỗi khách không có đơn kế tiếp: `next_order_day` và `days_to_next` là NULL.

Cột output đúng thứ tự: `order_id`, `customer_id`, `customer_name`, `order_day`, `next_order_day`, `days_to_next`.

Sắp xếp theo `customer_id`, rồi `order_day`, rồi `order_id`, tất cả tăng dần.

## Kết quả mong đợi (9 dòng)

```
 order_id | customer_id | customer_name | order_day  | next_order_day | days_to_next
----------+-------------+---------------+------------+----------------+--------------
      101 |           1 | An            | 2026-12-01 | 2026-12-04     |            3
      102 |           1 | An            | 2026-12-04 | 2026-12-06     |            2
      103 |           1 | An            | 2026-12-06 | NULL           |         NULL
      201 |           2 | Binh          | 2026-12-02 | 2026-12-09     |            7
      202 |           2 | Binh          | 2026-12-09 | NULL           |         NULL
      301 |           3 | Chi           | 2026-12-03 | NULL           |         NULL
      401 |           4 | Dung          | 2026-12-05 | 2026-12-05     |            0
      402 |           4 | Dung          | 2026-12-05 | 2026-12-08     |            3
      403 |           4 | Dung          | 2026-12-08 | NULL           |         NULL
```
