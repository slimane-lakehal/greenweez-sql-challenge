SELECT
  a.product_id AS product_a
  , b.product_id AS product_b
  , COUNT(*) AS orders_together
FROM sales AS a
JOIN sales AS b
  ON a.order_id = b.order_id
  AND a.product_id < b.product_id
GROUP BY a.product_id, b.product_id
ORDER BY orders_together DESC, product_a, product_b
LIMIT 10;
