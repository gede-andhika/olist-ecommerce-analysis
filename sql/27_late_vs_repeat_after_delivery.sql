-- 27_late_vs_repeat_after_delivery.sql
-- Tujuan: menguji apakah order pertama yang telat memengaruhi pembelian ulang,
--         dengan "membeli lagi" = order berikutnya dibuat SETELAH order pertama sampai
-- Dibandingkan dalam kuartal yang sama agar waktu observasinya setara

WITH urut AS (
    SELECT
        customer_unique_id,
        is_late,
        purchase_ts,
        delivered_ts,
        ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                           ORDER BY purchase_ts) AS urutan_order
    FROM orders_clean
),
pertama AS (
    SELECT * FROM urut WHERE urutan_order = 1
),
kembali AS (
    SELECT DISTINCT p.customer_unique_id
    FROM pertama p
    JOIN urut u
        ON p.customer_unique_id = u.customer_unique_id
       AND u.urutan_order > 1
       AND u.purchase_ts >= p.delivered_ts
)
SELECT
    DATE_TRUNC('quarter', p.purchase_ts)::date             AS kuartal_pertama,
    p.is_late                                              AS order_pertama_telat,
    COUNT(*)                                               AS jumlah_pelanggan,
    COUNT(k.customer_unique_id)                            AS membeli_lagi,
    ROUND(100.0 * COUNT(k.customer_unique_id) / COUNT(*), 2) AS persen_membeli_lagi
FROM pertama p
LEFT JOIN kembali k
    ON p.customer_unique_id = k.customer_unique_id
GROUP BY kuartal_pertama, order_pertama_telat
HAVING COUNT(*) >= 200
ORDER BY kuartal_pertama, order_pertama_telat;