SELECT  o.order_id, 
	o.customer_id, 
	c.customer_name,
	o.order_day, 
	LEAD(o.order_day) OVER w AS next_order_day,
	LEAD(o.order_day) OVER w - o.order_day AS days_to_next

FROM lead_orders o
JOIN lead_customers c ON c.customer_id = o.customer_id
WINDOW w AS (PARTITION BY o.customer_id ORDER BY o.order_day);
