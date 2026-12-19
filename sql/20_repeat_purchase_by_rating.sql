-- 20_repeat_purchase_by_rating.sql
-- Tujuan: membandingkan tingkat pembelian ulang berdasaran rating order pertama

with urut as(
	select
		customer_unique_id,
		review_score,
		row_number() over(partition by customer_unique_id
							order by purchase_ts) as urutan_order,
		count(*) over(partition by customer_unique_id) as total_order_pelanggan
	from orders_clean
	
)
select
	review_score,
	count(*) as jumlah_pelannggan,
	count(*) filter(where total_order_pelanggan > 1) as membeli_lagi,
	round(100.0 * count(*) filter(where total_order_pelanggan > 1)
		/ count(*),2) as persen_membeli_lagi
from urut
where urutan_order = 1 and review_score is not null
group by review_score
order by review_score;