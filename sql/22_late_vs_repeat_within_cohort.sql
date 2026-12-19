-- 22_late_vs_repeat_within_cohort.sql
-- Tujuan: membandingkan pembelian ulang pelaggan telat vs tidak telat dalam kuartal yang sama

with urut as (
	select 
		customer_unique_id,
		is_late,
		purchase_ts,
		row_number() over(partition by customer_unique_id
							order by purchase_ts) as urutan_order,
		count(*) over(partition by customer_unique_id) as total_order_pelanggan
	from orders_clean
)
select
	date_trunc('quarter',purchase_ts)::date as kuartal_pertama,
	is_late                                              as order_pertama_telat,
    count(*)                                             as jumlah_pelanggan,
    count(*) filter(where total_order_pelanggan > 1)    as membeli_lagi,
    round(100.0 * count(*) filter (where total_order_pelanggan > 1)
          / count(*), 2)                                 as persen_membeli_lagi
from urut
where urutan_order = 1
group by kuartal_pertama, order_pertama_telat
having count(*) >= 200
order by kuartal_pertama, order_pertama_telat;