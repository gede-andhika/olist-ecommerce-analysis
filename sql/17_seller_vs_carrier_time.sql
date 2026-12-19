-- 17_seller_vs_carrier_time.sql
-- Tujuan: membandingkan lama proses seller dan lama antar kurir pada order tepat waktu vs telat

select
	case when oc.is_late then 'Telat' else 'Tepat waktu' end as status_kirim,
	count(*) as jumlah_order,
	round(avg(extract(epoch from
	(o.order_delivered_carrier_date::timestamp
	- o.order_purchase_timestamp::timestamp)) / 86400)::numeric,1) as hari_proses_seller,
	round(avg(extract(epoch from
	(o.order_delivered_customer_date::timestamp
	- o.order_delivered_carrier_date::timestamp)) / 86400)::numeric,1) as hari_antar_kurir
from orders_clean oc
join orders o on oc.order_id = o.order_id
where o.order_delivered_carrier_date is not null
	and o.order_delivered_carrier_date::timestamp >= o.order_purchase_timestamp::timestamp
 	and o.order_delivered_customer_date::timestamp >= o.order_delivered_carrier_date::timestamp
group by status_kirim
order by status_kirim;
