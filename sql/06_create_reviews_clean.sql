-- 05_create_reviews_clean.sql
-- Tujuan: membuat tabel review bersih, 1 order = 1 review(yg terbaru)

create table reviews_clean as 
select 
	order_id,
	review_id,
	review_score,
	review_creation_date::timestamp as review_creation_ts,
	review_answer_timestamp::timestamp as review_answer_ts
from(
	select
		*,
		row_number() over(
			partition by order_id
			order by review_answer_timestamp desc, review_id
	) as urutan
	from order_reviews
)as t
where urutan = 1;