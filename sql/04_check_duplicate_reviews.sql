-- 04_check_duplicate_reviews.sql
-- Tujuan: mengecek apakah satu order punya lebih dari satu review

SELECT
    COUNT(*) AS total_review,
    COUNT(DISTINCT order_id) AS order_unik_direview,
    COUNT(*) - COUNT(DISTINCT order_id) AS review_tambahan
FROM order_reviews;