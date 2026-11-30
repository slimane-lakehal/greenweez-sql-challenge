WITH product_orders AS (
  SELECT product_id, COUNT(*) AS nb_orders
  FROM sales
  GROUP BY product_id
)
, pairs AS (
  SELECT a.product_id AS product_a, b.product_id AS product_b, COUNT(*) AS orders_together
  FROM sales AS a
  JOIN sales AS b
    ON a.order_id = b.order_id
    AND a.product_id < b.product_id
  GROUP BY a.product_id, b.product_id
  HAVING COUNT(*) >= 200
)
, total AS (
  SELECT COUNT(DISTINCT order_id) AS total_orders
  FROM sales
)
SELECT
  pairs.product_a
  , pairs.product_b
  , pairs.orders_together
  , pa.nb_orders AS orders_a
  , pb.nb_orders AS orders_b
  , ROUND(pairs.orders_together * total.total_orders / (pa.nb_orders * pb.nb_orders), 2) AS lift
FROM pairs
JOIN product_orders AS pa ON pairs.product_a = pa.product_id
JOIN product_orders AS pb ON pairs.product_b = pb.product_id
CROSS JOIN total
ORDER BY lift DESC, product_a, product_b
LIMIT 10;
