USE olist_project;

WITH filter_cases AS (
    SELECT 'All' AS selection, NULL AS state, NULL AS payment_type,
           NULL AS order_status, NULL AS category
    UNION ALL SELECT 'AL', 'AL', NULL, NULL, NULL
    UNION ALL SELECT 'credit_card', NULL, 'credit_card', NULL, NULL
    UNION ALL SELECT 'canceled', NULL, NULL, 'canceled', NULL
    UNION ALL SELECT 'health_beauty', NULL, NULL, NULL, 'health_beauty'
    UNION ALL SELECT 'SP + credit_card + delivered', 'SP', 'credit_card', 'delivered', NULL
),
payment_orders AS (
    SELECT DISTINCT order_id, payment_type
    FROM olist_order_payments_dataset
    WHERE payment_type = 'credit_card'
),
all_items AS (
    SELECT order_id, SUM(price) AS revenue, COUNT(*) AS items
    FROM olist_order_items_dataset
    GROUP BY order_id
),
category_items AS (
    SELECT i.order_id, t.product_category_name_english AS category,
           SUM(i.price) AS revenue, COUNT(*) AS items
    FROM olist_order_items_dataset i
    JOIN olist_products_dataset p ON p.product_id = i.product_id
    JOIN product_category_name_translation t
         ON t.product_category_name = p.product_category_name
    WHERE t.product_category_name_english = 'health_beauty'
    GROUP BY i.order_id, t.product_category_name_english
),
scoped_orders AS (
    SELECT f.selection, o.order_id, o.order_status, c.customer_unique_id,
           CASE WHEN f.category IS NULL THEN a.revenue ELSE ci.revenue END AS revenue,
           CASE WHEN f.category IS NULL THEN a.items ELSE ci.items END AS items
    FROM filter_cases f
    CROSS JOIN olist_orders_dataset o
    JOIN olist_customers_dataset c ON c.customer_id = o.customer_id
    LEFT JOIN all_items a ON a.order_id = o.order_id
    LEFT JOIN payment_orders po ON po.order_id = o.order_id AND po.payment_type = f.payment_type
    LEFT JOIN category_items ci ON ci.order_id = o.order_id AND ci.category = f.category
    WHERE (f.state IS NULL OR c.customer_state = f.state)
      AND (f.order_status IS NULL OR o.order_status = f.order_status)
      AND (f.payment_type IS NULL OR po.order_id IS NOT NULL)
      AND (f.category IS NULL OR ci.order_id IS NOT NULL)
)
SELECT s.selection,
       COUNT(*) AS orders,
       COUNT(DISTINCT s.customer_unique_id) AS customers,
       ROUND(COALESCE(SUM(s.revenue), 0), 2) AS revenue,
       COUNT(s.items) AS revenue_orders,
       ROUND(SUM(s.revenue) / NULLIF(COUNT(s.items), 0), 2) AS average_order_value,
       COALESCE(SUM(s.items), 0) AS items,
       ROUND(SUM(s.order_status = 'delivered') / COUNT(*), 4) AS delivery_rate
FROM scoped_orders s
GROUP BY s.selection
ORDER BY FIELD(s.selection, 'All', 'AL', 'credit_card', 'canceled',
               'health_beauty', 'SP + credit_card + delivered');
