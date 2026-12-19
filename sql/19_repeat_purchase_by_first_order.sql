--19_repeat_purchase_by_first_order.sql
-- Tujuan: membandingkan tingkat pembeli ulang  pelanggan bersadarkan pengalaman order pertamanya

with urut as(
	select
		customer_unique_id,
		is_late,
		row_number() over(partition by customer_unique_id
							order by purchase_ts) as urutan_order,
		count(*) over(partition by customer_unique_id) as total_order_pelanggan
	from orders_clean
)
select
	is_late as order_pertama_telat,
	count(*) as total_pelanggan,
	count(*) filter(where total_order_pelanggan > 1) as membeli_lagi,
	round(100.0 * count(*) filter(where total_order_pelanggan > 1)
		/count(*),2) as persen_membeli_lagi
from urut
where urutan_order = 1
group by is_late
order by is_late;