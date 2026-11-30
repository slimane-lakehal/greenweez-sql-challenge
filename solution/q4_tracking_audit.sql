WITH sales_orders AS (
  SELECT order_id, SUM(revenue) AS turnover
  FROM sales
  WHERE order_date >= '2021-06-01'
  GROUP BY order_id
)
SELECT
  CASE
    WHEN sales_orders.order_id IS NULL THEN 'web_only'
    WHEN web.order_id IS NULL THEN 'sales_only'
    WHEN web.turnover IS NULL THEN 'both_no_amount'
    WHEN ABS(web.turnover - sales_orders.turnover) <= 1 THEN 'both_match'
    ELSE 'both_mismatch'
  END AS status
  , COUNT(*) AS nb_orders
  , SUM(sales_orders.turnover) AS sales_turnover
  , SUM(web.turnover) AS web_turnover
FROM sales_orders
FULL OUTER JOIN web_orders AS web
  ON sales_orders.order_id = web.order_id
GROUP BY status
ORDER BY status;
