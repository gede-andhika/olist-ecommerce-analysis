-- 18_carrier_time_median.sql
-- Tujuan: memeriksa apakah rata-rata lama antar kurir terdistrosi oleh kasus ekstream

select 
	case when oc.is_late then 'Telat' else 'Tepat Waktu' end as status_kirim,
	count(*) as jumlah_order,
	round(avg(extract(epoch from
		(o.order_delivered_customer_date::timestamp
		- o.order_delivered_carrier_date::timestamp)) /86400)::numeric,1) as rata_rata_hari,
	round((percentile_cont(0.5) within group(order by
		(extract(epoch from 
			(o.order_delivered_customer_date::timestamp
			- o.order_delivered_carrier_date::timestamp)) / 86400)::double precision
			))::numeric,1) as median_hari,
	round((percentile_cont(0.9) within group (order by
	(extract(epoch from
	(o.order_delivered_customer_date::timestamp
	- o.order_delivered_carrier_date::timestamp)) / 86400)::double precision
	))::numeric,1) as persentil_90_hari
from orders_clean oc
join orders o on oc.order_id = o.order_id
where o.order_delivered_carrier_date is not null
	and o.order_delivered_carrier_date::timestamp >= o.order_purchase_timestamp::timestamp
	and o.order_delivered_customer_date::timestamp >= o.order_delivered_carrier_date::timestamp
	group by status_kirim
	order by status_kirim;