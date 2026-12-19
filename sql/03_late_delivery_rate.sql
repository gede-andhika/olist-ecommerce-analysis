-- 03_late_delivery_rate.sql
-- Tujuan: menghitung berapa persen order delivered yang sampai lebih lambat dari estimasi

select 
	count(*) as total_order,
	sum(case when order_delivered_customer_date::timestamp 
		> order_estimated_delivery_date::timestamp
		then 1 else 0 end) as order_telat,
	round(100.0 * sum(case when order_delivered_customer_date::timestamp
		> order_estimated_delivery_date::timestamp
		then 1 else 0 end) / count(*),2) as persen_telat
from orders
where order_status = 'delivered' and order_delivered_customer_date is not null;