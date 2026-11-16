# Week 9 — Cohort retention by channel

**Date:** brief sent 2026-11-16; completed 2026-11-16 (Australia/Sydney).

Load the tables with `psql -d practice -f week09/setup.sql`.

## Scenario

Online fashion store. Marketing wants to see whether new customers from each acquisition channel (Organic, Paid, Referral) come back and order in later months.

## Schema and sample data

`channels(channel_id, channel_name)`

| channel_id | channel_name |
| ---: | --- |
| 1 | Organic |
| 2 | Paid |
| 3 | Referral |

`customers(customer_id, customer_name, channel_id)`

| customer_id | customer_name | channel_id |
| ---: | --- | ---: |
| 1 | Ana | 1 |
| 2 | Ben | 1 |
| 3 | Cam | 1 |
| 4 | Ivy | 1 |
| 5 | Dan | 2 |
| 6 | Eve | 2 |
| 7 | Ken | 2 |
| 8 | Fay | 2 |
| 9 | Gia | 3 |
| 10 | Hugo | 3 |

`orders(order_id, customer_id, ordered_at, status)`

| order_id | customer_id | ordered_at | status |
| ---: | ---: | --- | --- |
| 101 | 4 | 2026-08-10 11:00:00 | cancelled |
| 102 | 7 | 2026-08-02 09:00:00 | cancelled |
| 103 | 1 | 2026-08-05 14:20:00 | completed |
| 104 | 2 | 2026-08-18 10:00:00 | completed |
| 105 | 5 | 2026-08-07 16:00:00 | completed |
| 106 | 3 | 2026-09-03 12:00:00 | completed |
| 107 | 1 | 2026-09-12 15:00:00 | completed |
| 108 | 2 | 2026-09-20 11:00:00 | completed |
| 109 | 2 | 2026-09-28 18:00:00 | completed |
| 110 | 6 | 2026-09-15 13:00:00 | completed |
| 111 | 7 | 2026-09-25 17:00:00 | completed |
| 112 | 9 | 2026-09-08 10:00:00 | completed |
| 113 | 1 | 2026-09-30 20:00:00 | cancelled |
| 114 | 1 | 2026-10-08 11:00:00 | completed |
| 115 | 8 | 2026-10-04 09:30:00 | completed |
| 116 | 6 | 2026-10-20 14:00:00 | completed |
| 117 | 10 | 2026-10-12 16:45:00 | completed |
| 118 | 3 | 2026-10-10 12:00:00 | completed |
| 119 | 8 | 2026-11-06 10:00:00 | cancelled |
| 120 | 10 | 2026-11-15 13:00:00 | completed |

`order_items(item_id, order_id, quantity, unit_price)`

| item_id | order_id | quantity | unit_price |
| ---: | ---: | ---: | ---: |
| 1 | 101 | 1 | 999.00 |
| 2 | 102 | 2 | 200.00 |
| 3 | 103 | 2 | 50.00 |
| 4 | 103 | 1 | 50.00 |
| 5 | 104 | 1 | 200.00 |
| 6 | 105 | 1 | 180.00 |
| 7 | 105 | 2 | 60.00 |
| 8 | 106 | 3 | 30.00 |
| 9 | 107 | 1 | 80.00 |
| 10 | 108 | 1 | 25.00 |
| 11 | 109 | 1 | 15.00 |
| 12 | 110 | 1 | 70.00 |
| 13 | 110 | 2 | 25.00 |
| 14 | 111 | 4 | 20.00 |
| 15 | 112 | 1 | 75.00 |
| 16 | 113 | 5 | 100.00 |
| 17 | 114 | 2 | 30.00 |
| 18 | 115 | 1 | 40.00 |
| 19 | 115 | 1 | 70.00 |
| 20 | 116 | 1 | 50.00 |
| 21 | 117 | 1 | 95.00 |
| 22 | 118 | 1 | 30.00 |
| 23 | 118 | 2 | 20.00 |
| 24 | 119 | 1 | 200.00 |
| 25 | 120 | 1 | 45.00 |

`cohort_months(month_start)`: `2026-08-01`, `2026-09-01`, `2026-10-01`.

`month_offsets(month_offset)`: `0`, `1`, `2`.

## Brief

Only `completed` orders count. Ignore `cancelled` orders when finding a customer's first order, counting active customers, and computing revenue.

A customer's cohort is the month of their earliest completed order. Report cohorts `2026-08`, `2026-09`, `2026-10`, each at `month_offset` 0, 1, 2; the activity month is the cohort month plus the offset.

Every channel must have a row for every (cohort month, offset) pair, even when no customers from that channel had their first completed order in that cohort month.

Output these columns in exactly this order:

- `cohort_month`: text, `YYYY-MM`
- `channel_name`
- `month_offset`
- `activity_month`: text, `YYYY-MM` (cohort month + offset)
- `cohort_size`: number of distinct customers whose first completed order was in that cohort month and channel; `0` if none
- `active_customers`: distinct customers from that cohort and channel who placed a completed order in the activity month; `0` if none
- `revenue`: `SUM(quantity * unit_price)` of completed orders placed in the activity month by customers in that cohort and channel; `NULL` if no such orders (not `0`)
- `retention_pct`: `active_customers / cohort_size * 100` rounded to 1 decimal; `0.0` if the cohort has customers but nobody returned; `NULL` if `cohort_size = 0`
- `prev_retention`: `retention_pct` at the previous `month_offset` for the same channel and cohort month; `NULL` at offset 0
- `retention_rank`: `DENSE_RANK` within each `month_offset` across all cohorts and channels, highest `retention_pct` first, `NULL`s last; a real `0.0` ranks before `NULL`

Sort by `cohort_month`, `month_offset`, `retention_rank`, `channel_name`.

### Expected output (27 rows)

```
cohort_month  channel_name  month_offset  activity_month  cohort_size  active_customers  revenue  retention_pct  prev_retention  retention_rank
2026-08       Organic                  0  2026-08                   2                 2   350.00          100.0            NULL               1
2026-08       Paid                     0  2026-08                   1                 1   300.00          100.0            NULL               1
2026-08       Referral                 0  2026-08                   0                 0     NULL           NULL            NULL               2
2026-08       Organic                  1  2026-09                   2                 2   120.00          100.0           100.0               1
2026-08       Paid                     1  2026-09                   1                 0     NULL            0.0           100.0               3
2026-08       Referral                 1  2026-09                   0                 0     NULL           NULL            NULL               4
2026-08       Organic                  2  2026-10                   2                 1    60.00           50.0           100.0               1
2026-08       Paid                     2  2026-10                   1                 0     NULL            0.0             0.0               2
2026-08       Referral                 2  2026-10                   0                 0     NULL           NULL            NULL               3
2026-09       Organic                  0  2026-09                   1                 1    90.00          100.0            NULL               1
2026-09       Paid                     0  2026-09                   2                 2   200.00          100.0            NULL               1
2026-09       Referral                 0  2026-09                   1                 1    75.00          100.0            NULL               1
2026-09       Organic                  1  2026-10                   1                 1    70.00          100.0           100.0               1
2026-09       Paid                     1  2026-10                   2                 1    50.00           50.0           100.0               2
2026-09       Referral                 1  2026-10                   1                 0     NULL            0.0           100.0               3
2026-09       Organic                  2  2026-11                   1                 0     NULL            0.0           100.0               2
2026-09       Paid                     2  2026-11                   2                 0     NULL            0.0            50.0               2
2026-09       Referral                 2  2026-11                   1                 0     NULL            0.0             0.0               2
2026-10       Paid                     0  2026-10                   1                 1   110.00          100.0            NULL               1
2026-10       Referral                 0  2026-10                   1                 1    95.00          100.0            NULL               1
2026-10       Organic                  0  2026-10                   0                 0     NULL           NULL            NULL               2
2026-10       Referral                 1  2026-11                   1                 1    45.00          100.0           100.0               1
2026-10       Paid                     1  2026-11                   1                 0     NULL            0.0           100.0               3
2026-10       Organic                  1  2026-11                   0                 0     NULL           NULL            NULL               4
2026-10       Paid                     2  2026-12                   1                 0     NULL            0.0             0.0               2
2026-10       Referral                 2  2026-12                   1                 0     NULL            0.0           100.0               2
2026-10       Organic                  2  2026-12                   0                 0     NULL           NULL            NULL               3
```
