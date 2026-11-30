SELECT
  sales.product_id
  , SUM(sales.quantity) AS qty
  , SUM(sales.revenue) AS turnover
  , SUM(sales.revenue - sales.quantity * products.purchase_price) AS margin
  , ROUND(100 * SUM(sales.revenue - sales.quantity * products.purchase_price)
      / NULLIF(SUM(sales.revenue), 0), 2) AS margin_rate
FROM sales
JOIN products
  ON sales.product_id = products.product_id
GROUP BY sales.product_id
HAVING SUM(sales.revenue - sales.quantity * products.purchase_price) < 0
   AND SUM(sales.quantity) >= 10
ORDER BY margin, sales.product_id
LIMIT 10;
