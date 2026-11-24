# Week 10 review

**Date:** 2026-11-24 (Australia/Sydney).

**Level:** 53 → 56/100.

**Result:** Matched all 4 expected rows, including the NULL vs 0.0 distinction (Email Newsletter rates → NULL, paid_share_pct → 0.0).

## What went well

- `MIN` timestamp per step combined with strict-order comparisons correctly excluded edge cases: user 204 (signup before visit) and user 301 (trial_start before signup) were both dropped from the right steps.
- After seeing Email Newsletter show `0.0` for `signup_rate_pct` and `paid_rate_pct`, the rates were self-corrected back to `NULLIF`-based `NULL` without a nudge. This is an improvement on weeks 8–9 where the force-to-0 habit persisted.
- All campaigns were kept in the result via `LEFT JOIN` from the `campaigns` table, so Email Newsletter (no users) appeared with zeros.
- `paid_share_pct` was computed with `SUM(paid) OVER ()` as a window, which is the right tool.

## Logic misses

1. **`events_full_dedup` DISTINCT includes `event_id`, so it removes nothing.** `event_id` is a primary key; every row is already distinct once it is included. The deduplication that matters is per `(user_id, event_name)`, which the `MIN` in `user_stage_times` handles. The DISTINCT step is redundant.
2. **Joins on `campaign_name` instead of `campaign_id`.** Joining string names works here because names are unique, but joining on the integer key is safer (names can change or collide).
3. **`LEFT JOIN` + `WHERE campaign_name IS NOT NULL` is effectively an `INNER JOIN`.** The `WHERE` filter in `user_stage_times` drops rows where `campaign_name` is NULL, which are exactly the unmatched left rows. This pattern was also flagged in weeks 2, 3, 4, and 6.
4. **`is_internal = 'false'` compares a boolean to a string literal.** Postgres coerces this, but the idiomatic form is `NOT u.is_internal` or `u.is_internal = false` (without quotes).
5. **Typos in event name values (`'visitor'`, `'trial'`) gave silently wrong counts in early drafts.** A quick `SELECT DISTINCT event_name FROM events` before writing the CASE expressions would have caught this immediately.

## Syntax scorecard (0 slips)

First fully clean week. No missing commas, no `GROUP BY` omissions, no ambiguous names, no dialect mix-ups.

## Tóm tắt

Khớp cả 4 dòng kết quả, kể cả NULL vs 0.0, và tự sửa COALESCE trên rate mà không cần nhắc — cải thiện so với tuần 8–9. MIN timestamp + so sánh thứ tự chặt xử lý đúng user 204 và 301. Level 53 → 56. Scorecard tuần đầu tiên không có lỗi syntax. Điểm cần cải thiện: DISTINCT trên event_id không loại trùng được gì; join trên name thay vì id; LEFT JOIN rồi lọc NULL hiệu quả là INNER JOIN; `'false'` cho boolean.
