--02_Check_missing_value_delivery_daye.sql
--Tujuan: mengecek apakah order delivered punya tanggal sampai yang lengkap

select
	count(*) as total_delivered,
	count(order_delivered_customer_date) as punya_tanggal_sampai,
	count(*) - count(order_delivered_customer_date) as tanggal_kosong
from orders
where order_status = 'delivered';