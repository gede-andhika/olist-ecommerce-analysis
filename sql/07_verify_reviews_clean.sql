SELECT COUNT(*) AS total_baris, COUNT(DISTINCT order_id) AS order_unik
FROM reviews_clean;