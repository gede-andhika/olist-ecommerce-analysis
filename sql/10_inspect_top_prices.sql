-- 10_inspect_top_prices.sql
-- Tujuan: melihat 10 item termahal berseta kategorinya untuk melihat apakah harganya wajar

select 
	oi.order_id,
	oi.price,
	oi.freight_value,
	t.product_category_name_english as kategori
from order_items oi
join products p
	on oi.product_id = p.product_id
left join product_category_name_translation t
	on p.product_category_name = t.product_category_name
order by oi.price desc
limit 10;