-- 14_delay_buckets_vs_rating.sql
-- Tujuan: melihat apakah rating turun seiring makin lamanya keterlambatan

select 
	case 
		when selisih_hari <= 0 then '1. Tepat waktu / lebih cepat'
		when selisih_hari between 1 and 3 then '2. Telat 1-3 hari'
		when selisih_hari between 4 and 7 then '3. Telat 4-7 hari'
		else '4. Telat lebih dari 7 hari'
	end as kelompok,
	count(*) as jumlah_order,
	count(review_score) as punya_review,
	round(avg(review_score)::numeric, 2) as rata_rating,
	round(100.0 * count(*) filter(where review_score = 1)
	/ count(review_score), 2) as persen_bintang_1
from orders_clean
group by 1
order by 1;