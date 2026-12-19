-- 09_check_price_freight.sql
-- Tujuan: mencari harga atau ongkir yang janggal di order_items

select
	count(*) as total_item,
	count(*) filter(where price is null) as harga_kosong,
	count(*) filter(where price <= 0) as harga_nol_atau_negatif,
	count(*) filter(where freight_value < 0) as ongkir_negatif,
	min(price) as harga_terendah,
	max(price) as harga_tertinggi,
	round(avg(price)::numeric, 2) as harga_rata_rata
	from order_items