-- 26_same_category_repurchase_adjusted.sql
-- Tujuan: persen pembelian ulang kategori sama, setelah mengeluarkan order kedua dalam 24 jam,
--         dibandingkan dengan persen yang diharapkan jika kategori dipilih tanpa kaitan
-- Cakupan: pelanggan yang pertama kali membeli di 2017 Q1-Q2

WITH urut AS (
    SELECT
        customer_unique_id,
        order_id,
        purchase_ts,
        ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                           ORDER BY purchase_ts) AS urutan_order
    FROM orders_clean
),
kategori AS (
    SELECT
        oi.order_id,
        t.product_category_name_english AS kategori,
        ROW_NUMBER() OVER (PARTITION BY oi.order_id
                           ORDER BY oi.price DESC, oi.order_item_id) AS rn
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
),
pasangan AS (
    SELECT
        k1.kategori AS kategori_pertama,
        k2.kategori AS kategori_kedua
    FROM urut u1
    JOIN urut u2
        ON u1.customer_unique_id = u2.customer_unique_id
       AND u1.urutan_order = 1
       AND u2.urutan_order = 2
    JOIN kategori k1 ON u1.order_id = k1.order_id AND k1.rn = 1
    JOIN kategori k2 ON u2.order_id = k2.order_id AND k2.rn = 1
    WHERE u1.purchase_ts >= '2017-01-01'
      AND u1.purchase_ts <  '2017-07-01'
      AND k1.kategori IS NOT NULL
      AND k2.kategori IS NOT NULL
      AND u2.purchase_ts - u1.purchase_ts >= INTERVAL '1 day'
),
d1 AS (
    SELECT kategori_pertama AS kategori,
           COUNT(*)::numeric / SUM(COUNT(*)) OVER () AS p
    FROM pasangan GROUP BY kategori_pertama
),
d2 AS (
    SELECT kategori_kedua AS kategori,
           COUNT(*)::numeric / SUM(COUNT(*)) OVER () AS p
    FROM pasangan GROUP BY kategori_kedua
)
SELECT
    (SELECT COUNT(*) FROM pasangan)                                    AS pelanggan_membeli_lagi,
    (SELECT COUNT(*) FROM pasangan
     WHERE kategori_pertama = kategori_kedua)                          AS kategori_sama,
    ROUND(100.0 * (SELECT COUNT(*) FROM pasangan
                   WHERE kategori_pertama = kategori_kedua)
          / (SELECT COUNT(*) FROM pasangan), 2)                        AS persen_kategori_sama,
    ROUND(100 * (SELECT SUM(d1.p * d2.p)
                 FROM d1 JOIN d2 ON d1.kategori = d2.kategori), 2)     AS persen_kebetulan;