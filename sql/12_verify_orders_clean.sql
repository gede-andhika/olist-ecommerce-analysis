-- 12_verify_orders_clean.sql
-- Tujuan: memastikan orders_clean berisi 1 order = 1 baris, dan melihat persen telat versi per hari

select
    count(*)                          as total_baris,
    count(DISTINCT order_id)          as order_unik,
    count(review_score)               as punya_review,
    ROUND(100.0 * avg(is_late::int), 2) as persen_telat
from orders_clean;