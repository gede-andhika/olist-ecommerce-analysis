-- 25_days_to_second_order.sql
-- Tujuan: melihat berapa lama jeda antara order pertama dan kedua
-- Cakupan: pelanggan yang pertama kali membeli di 2017 Q1-Q2

WITH urut AS (
    SELECT
        customer_unique_id,
        purchase_ts,
        ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                           ORDER BY purchase_ts) AS urutan_order
    FROM orders_clean
),
selisih AS (
    SELECT
        u1.customer_unique_id,
        EXTRACT(EPOCH FROM (u2.purchase_ts - u1.purchase_ts)) / 86400 AS hari_ke_order_kedua
    FROM urut u1
    JOIN urut u2
        ON u1.customer_unique_id = u2.customer_unique_id
       AND u1.urutan_order = 1
       AND u2.urutan_order = 2
    WHERE u1.purchase_ts >= '2017-01-01'
      AND u1.purchase_ts <  '2017-07-01'
)
SELECT
    CASE
        WHEN hari_ke_order_kedua < 1  THEN '1. Dalam 24 jam'
        WHEN hari_ke_order_kedua < 7  THEN '2. 1-7 hari'
        WHEN hari_ke_order_kedua < 30 THEN '3. 7-30 hari'
        WHEN hari_ke_order_kedua < 90 THEN '4. 1-3 bulan'
        ELSE '5. Lebih dari 3 bulan'
    END                                                       AS kelompok_jeda,
    COUNT(*)                                                  AS jumlah_pelanggan,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)        AS persen
FROM selisih
GROUP BY kelompok_jeda
ORDER BY kelompok_jeda;