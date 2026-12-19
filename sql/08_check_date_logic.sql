-- 08_check_date_logic.sql
-- Tujuan: mencari urutan tanggal yang tidak masuk akal pada order delivered

select 
	count(*) as total_oreder,
	count(*) filter(where order_delivered_customer_date::timestamp
					< order_purchase_timestamp::timestamp) as sampai_sebelum_dibeli,
	count(*) filter(where order_delivered_carrier_date::timestamp
					< order_purchase_timestamp::timestamp) as dikirim_sebelum_dibeli,
	count(*) filter(where order_delivered_customer_date::timestamp
					< order_delivered_carrier_date::timestamp) as sampai_sebelum_dikirim
from orders
where order_status = 'delivered'
	and order_delivered_customer_date is not null;