-- 11_create_orders_clean.sql
-- Tujuan: membuat tabel analisis utama, 1 order = 1 baris

CREATE TABLE orders_clean AS
WITH items AS (
    SELECT
        order_id,
        COUNT(*)           AS jumlah_item,
        SUM(price)         AS revenue,
        SUM(freight_value) AS ongkir
    FROM order_items
    GROUP BY order_id
)
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_state,
    o.order_purchase_timestamp::timestamp       AS purchase_ts,
    o.order_delivered_customer_date::timestamp  AS delivered_ts,
    o.order_estimated_delivery_date::timestamp  AS estimated_ts,
    i.jumlah_item,
    i.revenue,
    i.ongkir,
    r.review_score,
    o.order_delivered_customer_date::timestamp::date
        - o.order_purchase_timestamp::timestamp::date   AS lama_kirim_hari,
    o.order_delivered_customer_date::timestamp::date
        - o.order_estimated_delivery_date::timestamp::date AS selisih_hari,
    (o.order_delivered_customer_date::timestamp::date
        > o.order_estimated_delivery_date::timestamp::date) AS is_late
FROM orders o
JOIN customers c      ON o.customer_id = c.customer_id
JOIN items i          ON o.order_id = i.order_id
LEFT JOIN reviews_clean r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;
create table orders_clean as 
with items as(
	select
		order_id,
		count(*) as jumlah_item,
		sum(price) as revenue,
		sum(freight_value) as ongkir
	from order_items
	group by order_id
)
select
	o.order_id,
	c.customer_unique_id,
    c.customer_state,
    o.order_purchase_timestamp::timestamp       AS purchase_ts,
    o.order_delivered_customer_date::timestamp  AS delivered_ts,
    o.order_estimated_delivery_date::timestamp  AS estimated_ts,
    i.jumlah_item,
    i.revenue,
    i.ongkir,
    r.review_score,
    o.order_delivered_customer_date::timestamp::date
        - o.order_purchase_timestamp::timestamp::date   AS lama_kirim_hari,
    o.order_delivered_customer_date::timestamp::date
        - o.order_estimated_delivery_date::timestamp::date AS selisih_hari,
    (o.order_delivered_customer_date::timestamp::date
        > o.order_estimated_delivery_date::timestamp::date) AS is_late
from orders o
join customers c on o.customer_id = c.customer_id
join items i on o.order_id = i.order_id
left join reviews_clean r on o.order_id = r.order_id
where o.order_status = 'delivered' and o.order_delivered_customer_date is not null

	