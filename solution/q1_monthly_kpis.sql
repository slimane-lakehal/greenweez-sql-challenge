SELECT
  month(order_date) AS month
  , COUNT(DISTINCT order_id) AS nb_orders
  , COUNT(DISTINCT product_id) AS nb_products
  , SUM(revenue) AS turnover
  , ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS average_basket
FROM sales
GROUP BY month(order_date)
ORDER BY month;
