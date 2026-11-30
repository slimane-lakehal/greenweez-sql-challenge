WITH orders AS (
  SELECT
    sales.order_id
    , SUM(sales.revenue) AS turnover
    , SUM(sales.revenue - sales.quantity * products.purchase_price) AS margin
  FROM sales
  JOIN products
    ON sales.product_id = products.product_id
  GROUP BY sales.order_id
)
, orders_operational AS (
  SELECT
    orders.order_id
    , orders.turnover
    , orders.margin + shipping.shipping_fee - shipping.log_cost - shipping.ship_cost AS operational_margin
  FROM orders
  JOIN shipping
    ON orders.order_id = shipping.order_id
)
SELECT
  sessions.channel_grouping
  , COUNT(*) AS nb_sessions
  , COUNT(web.order_id) AS nb_orders
  , ROUND(100 * COUNT(web.order_id) / COUNT(*), 2) AS conversion_rate
  , ROUND(1000 * SUM(o.turnover) / COUNT(*), 2) AS turnover_per_1000_sessions
  , ROUND(1000 * SUM(o.operational_margin) / COUNT(*), 2) AS margin_per_1000_sessions
FROM sessions
LEFT JOIN web_orders AS web
  ON sessions.session_id = web.session_id
LEFT JOIN orders_operational AS o
  ON web.order_id = o.order_id
GROUP BY sessions.channel_grouping
ORDER BY margin_per_1000_sessions DESC, sessions.channel_grouping;
