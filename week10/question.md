# SQL tuần 10 — Funnel đăng ký theo campaign

**Thời gian:** ~30 phút.

Load bảng bằng `psql -d practice -f week10/setup.sql`.

## Bối cảnh

Bạn là DA của một app SaaS. Marketing muốn xem funnel tháng 11 của từng campaign: visit → signup → trial_start → paid.

## Schema và dữ liệu mẫu

`campaigns(campaign_id, campaign_name)`

| campaign_id | campaign_name |
| ---: | --- |
| 1 | Google Search |
| 2 | Facebook Ads |
| 3 | TikTok |
| 4 | Email Newsletter |

`funnel_steps(step_no, event_name)` — bảng phụ tra thứ tự bước

| step_no | event_name |
| ---: | --- |
| 1 | visit |
| 2 | signup |
| 3 | trial_start |
| 4 | paid |

`users(user_id, campaign_id, is_internal)`

| user_id | campaign_id | is_internal |
| ---: | ---: | --- |
| 101 | 1 | false |
| 102 | 1 | false |
| 103 | 1 | false |
| 104 | 1 | false |
| 105 | 1 | true |
| 201 | 2 | false |
| 202 | 2 | false |
| 203 | 2 | false |
| 204 | 2 | false |
| 301 | 3 | false |
| 302 | 3 | false |
| 303 | 3 | false |

`events(event_id, user_id, event_name, event_ts)`

| event_id | user_id | event_name | event_ts |
| ---: | ---: | --- | --- |
| 1 | 101 | visit | 2026-11-02 09:00 |
| 2 | 101 | visit | 2026-11-02 09:00 |
| 3 | 101 | signup | 2026-11-02 09:10 |
| 4 | 101 | trial_start | 2026-11-03 10:00 |
| 5 | 101 | paid | 2026-11-10 12:00 |
| 6 | 102 | visit | 2026-11-03 14:00 |
| 7 | 102 | signup | 2026-11-03 14:20 |
| 8 | 102 | trial_start | 2026-11-04 09:00 |
| 9 | 103 | visit | 2026-11-04 11:00 |
| 10 | 104 | visit | 2026-11-05 16:00 |
| 11 | 104 | signup | 2026-11-05 16:05 |
| 12 | 104 | paid | 2026-11-06 10:00 |
| 13 | 105 | visit | 2026-11-01 08:00 |
| 14 | 105 | signup | 2026-11-01 08:01 |
| 15 | 105 | trial_start | 2026-11-01 08:02 |
| 16 | 105 | paid | 2026-11-01 08:03 |
| 17 | 201 | visit | 2026-11-02 10:00 |
| 18 | 201 | signup | 2026-11-02 10:15 |
| 19 | 201 | trial_start | 2026-11-02 10:30 |
| 20 | 201 | paid | 2026-11-09 09:00 |
| 21 | 201 | paid | 2026-11-09 09:00 |
| 22 | 202 | visit | 2026-11-03 19:00 |
| 23 | 202 | signup | 2026-11-03 19:10 |
| 24 | 202 | signup | 2026-11-03 19:10 |
| 25 | 202 | trial_start | 2026-11-05 08:00 |
| 26 | 202 | paid | 2026-11-12 08:00 |
| 27 | 203 | visit | 2026-11-06 12:00 |
| 28 | 204 | signup | 2026-11-07 09:00 |
| 29 | 204 | visit | 2026-11-07 09:30 |
| 30 | 204 | trial_start | 2026-11-08 10:00 |
| 31 | 301 | visit | 2026-11-04 08:00 |
| 32 | 301 | trial_start | 2026-11-04 08:20 |
| 33 | 301 | signup | 2026-11-04 08:30 |
| 34 | 301 | paid | 2026-11-11 08:00 |
| 35 | 302 | visit | 2026-11-05 21:00 |
| 36 | 302 | visit | 2026-11-05 21:00 |

## Quy tắc

- Bỏ user nội bộ (`is_internal = true`).
- Event có thể bị gửi trùng. Mỗi user chỉ tính một lần ở mỗi bước.
- Funnel chặt theo thứ tự: user chỉ được tính ở một bước nếu đã được tính ở bước trước, và thời điểm đầu tiên của bước này ≥ thời điểm đầu tiên của bước trước.
- Campaign nào cũng phải có trong kết quả, kể cả campaign không có user.

## Output

Các cột theo đúng thứ tự:

- `campaign_name`
- `visitors`, `signups`, `trials`, `paid`
- `signup_rate_pct` = signups / visitors × 100 (1 chữ số thập phân)
- `paid_rate_pct` = paid / signups × 100 (1 chữ số thập phân)
- `paid_share_pct` = paid / tổng paid × 100 (1 chữ số thập phân)

Mẫu số bằng 0 thì `NULL`; 0 thật vẫn là `0` (hoặc `0.0`). `ORDER BY paid DESC, campaign_name`.

### Expected output

```
 campaign_name    | visitors | signups | trials | paid | signup_rate_pct | paid_rate_pct | paid_share_pct
------------------+----------+---------+--------+------+-----------------+---------------+----------------
 Facebook Ads     |        4 |       2 |      2 |    2 |            50.0 |         100.0 |           66.7
 Google Search    |        4 |       3 |      2 |    1 |            75.0 |          33.3 |           33.3
 Email Newsletter |        0 |       0 |      0 |    0 |            NULL |          NULL |            0.0
 TikTok           |        2 |       1 |      0 |    0 |            50.0 |           0.0 |            0.0
```
