-- 05_inspect_duplicate_reviews.sql
-- Tujuan: melihat order yang punya lebih dari sau review dan seberapa beda skornya

select 
	order_id,
	count(*) as jumlah_review,
	min(review_score) as skor_terendah,
	max(review_score) as skor_tertinggi
from order_reviews
group by order_id
having count(*) > 1
order by jumlah_review desc
limit 20;