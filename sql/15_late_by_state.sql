-- 15_late_by_state.sql
-- Tujuan: melikan negara bagian pembeli mana yang paling sering menerima paket telat

select 
	customer_state,
	count(*) as jumlah_order,
	count(*) filter(where is_late) as order_telat,
	round(100.0 * count(*) filter(where is_late) / count(*), 2) as persen_telat,
	round(avg(lama_kirim_hari)::numeric,1) as rata_lama_kirim_hari
from orders_clean
group by customer_state
having count(*) >= 500
order by persen_telat desc;

