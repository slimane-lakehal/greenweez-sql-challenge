-- No window functions: find the totals, find the best one, then join them.
WITH product_month AS (
  SELECT
    month(sales.order_date) AS month
    , sales.product_id
    , SUM(sales.revenue - sales.quantity * products.purchase_price) AS margin
  FROM sales
  JOIN products
    ON sales.product_id = products.product_id
  GROUP BY month(sales.order_date), sales.product_id
)
, month_stats AS (
  SELECT month, MAX(margin) AS best_margin, SUM(margin) AS month_margin
  FROM product_month
  GROUP BY month
)
SELECT
  product_month.month
  , product_month.product_id
  , product_month.margin
  , ROUND(100 * product_month.margin / month_stats.month_margin, 2) AS pct_of_month_margin
FROM product_month
JOIN month_stats
  ON product_month.month = month_stats.month
  AND product_month.margin = month_stats.best_margin
ORDER BY product_month.month, product_month.product_id;
