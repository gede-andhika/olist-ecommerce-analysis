--o1.check_order_status.sql
--tujuan: melihat sebaran status order sebelum memilih data yg dianalisis

select 
	order_status,
	count(*) as jumlah_order,
	round(100.0 * count(*) / sum(count(*)) over(), 2) as persen
from orders
group by order_status
order by jumlah_order desc;
