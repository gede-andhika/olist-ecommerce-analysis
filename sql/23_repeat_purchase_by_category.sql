-- 23_repeat_purchase_by_category.sql
-- TUjuan: membandingkan pembelian ulang berdaasarkan kategori di order pertama
-- catatan: hanya pelannggan yang pertama kali membeli di 2017 Q1-Q2 , supaya waktu observasi setara

with pelanggan as(
	select
		customer_unique_id,
		order_id,
		purchase_ts,
		row_number() over(partition by customer_unique_id
							order by purchase_ts) as urutan_order,
		count(*) over (partition by customer_unique_id) as total_order_pelanggan
	from orders_clean
),
kategori as (
    select
        oi.order_id,
        t.product_category_name_english as kategori,
        row_number() over(partition by oi.order_id
                           order by oi.price desc, oi.order_item_id) as rn
    from order_items oi
    join products p
        on oi.product_id = p.product_id
    left join product_category_name_translation t
        on p.product_category_name = t.product_category_name
)
select
    k.kategori,
    count(*)                                              as jumlah_pelanggan,
    count(*) filter (where f.total_order_pelanggan > 1)   as membeli_lagi,
    ROUND(100.0 * count(*) filter (where f.total_order_pelanggan > 1)
          / count(*), 2)                                  as persen_membeli_lagi
from pelanggan f
join kategori k
    on f.order_id = k.order_id and k.rn = 1
where f.urutan_order = 1
  and f.purchase_ts >= '2017-01-01'
  and f.purchase_ts <  '2017-07-01'
group by k.kategori
having count(*) >= 150
order by persen_membeli_lagi desc;
