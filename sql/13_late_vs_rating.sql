-- 13_late_vs_rating.sql;
-- Tujuan: membandingkan rating order tepat waktu vs telat

select 
	is_late,
	count(*) as jumlah_order,
	count(review_score) as punya_review,
	round(avg(review_score)::numeric,2) as rata_rating,
	round(100.0 * count(*) filter(where review_score = 1)
			/ count(review_score),2) as persen_bintang_1
from orders_clean
group by is_late
order by is_late;