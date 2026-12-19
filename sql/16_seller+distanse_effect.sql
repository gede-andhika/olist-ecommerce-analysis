-- 16_seller+distanse_effect.sql
-- Tujuan menguji apakah pengiriman satu negara bagian lebih cepat dan jarang telat

with jarak as(
	select
		oc.order_id,
		oc.is_late,
		oc.lama_kirim_hari,
		oc.review_score,
		bool_and(s.seller_state = oc.customer_state) as sama_negara_bagian
	from orders_clean oc
	join order_items oi on oc.order_id = oi.order_id
	join sellers s on oi.seller_id = s.seller_id
	group by oc.order_id, oc.is_late, oc.lama_kirim_hari, oc.review_score
)
select 
	sama_negara_bagian,
	count(*) as jumlah_order,
	round(100.0 * count(*) filter(where is_late)
		/ count(*),2) as persen_telat,
	round(avg(lama_kirim_hari)::numeric,1) as rata_lama_kirim,
	round(avg(review_score)::numeric,2) as rata_rating
from jarak
group by sama_negara_bagian
order by sama_negara_bagian;
