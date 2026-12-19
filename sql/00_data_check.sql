-- 00_data_check.sql
-- Tujuan: memastikan semua tabel Olist masuk utuh ke PostgreSQL
-- Temuan: order_items (112.650) > orders (99.441) karena 1 order bisa berisi banyak item

SELECT 'orders' AS tabel, COUNT(*) AS jumlah_baris FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products;
