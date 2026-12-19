-- 21_repeat_purchase_by_cohort.sql
-- Tujuan: memeriksa apakah persen pembelian ulang bergantung pada kapan pelanggan pertama kali membeli

with urut as (
    select
        customer_unique_id,
        purchase_ts,
        row_number() over (partition by customer_unique_id
                           order by purchase_ts)  as urutan_order,
        count(*)     over (partition by customer_unique_id) as total_order_pelanggan
    from orders_clean
)
select
    DATE_TRUNC('quarter', purchase_ts)::date             as kuartal_pertama,
    count(*)                                             as jumlah_pelanggan,
    count(*) filter (where total_order_pelanggan > 1)    as membeli_lagi,
    ROUND(100.0 * count(*) filter (where total_order_pelanggan > 1)
          / count(*), 2)                                 as persen_membeli_lagi
from urut
where urutan_order = 1
group by kuartal_pertama
having count(*) >= 500
order by kuartal_pertama;
