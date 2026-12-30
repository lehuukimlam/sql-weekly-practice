# Tuần 15 extra 1 — Tổng doanh thu lũy kế của từng khách

Bài nhỏ luyện tổng lũy kế. Đây là bài thêm, không thay bài tuần 15.

Database: PostgreSQL. Hai bảng đã có sẵn.

**`cum_customers`** — mỗi dòng là 1 khách. Khách Chi không có dòng nào trong `cum_sales`.

```
 customer_id | customer_name
-------------+---------------
           1 | An
           2 | Binh
           3 | Chi
```

**`cum_sales`** — mỗi dòng là 1 lần bán. Mỗi khách có tối đa 1 lần bán trong một ngày.

```
 sale_id | customer_id |  sale_day  | amount
---------+-------------+------------+--------
       1 |           1 | 2026-12-01 |  10.00
       2 |           1 | 2026-12-02 |   5.00
       3 |           1 | 2026-12-03 |  20.00
       4 |           2 | 2026-12-01 |   7.00
       5 |           2 | 2026-12-03 |   3.00
       6 |           2 | 2026-12-04 |   8.00
```

## Đề bài

Viết một query trả về một dòng cho mỗi lần bán trong `cum_sales`.

`running_amount` là tổng `amount` của khách đó, từ lần bán đầu tiên của khách đến lần bán ở dòng hiện tại, tính theo `sale_day`. Mỗi khách cộng riêng.

Khách không có lần bán nào thì không xuất hiện.

Cột output đúng thứ tự: `customer_id`, `customer_name`, `sale_day`, `amount`, `running_amount`.

Sắp xếp theo `customer_id` tăng dần, rồi `sale_day` tăng dần.

## Kết quả mong đợi (6 dòng)

```
 customer_id | customer_name |  sale_day  | amount | running_amount
-------------+---------------+------------+--------+----------------
           1 | An            | 2026-12-01 |  10.00 |          10.00
           1 | An            | 2026-12-02 |   5.00 |          15.00
           1 | An            | 2026-12-03 |  20.00 |          35.00
           2 | Binh          | 2026-12-01 |   7.00 |           7.00
           2 | Binh          | 2026-12-03 |   3.00 |          10.00
           2 | Binh          | 2026-12-04 |   8.00 |          18.00
```
