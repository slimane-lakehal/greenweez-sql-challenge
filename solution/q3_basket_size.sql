-- Step 1: one row per order. Step 2: add shipping. Step 3: group the orders by size.
WITH orders AS (
  SELECT
    sales.order_id
    , COUNT(*) AS nb_lines
    , SUM(sales.revenue) AS turnover
    , SUM(sales.revenue - sales.quantity * products.purchase_price) AS margin
  FROM sales
  JOIN products
    ON sales.product_id = products.product_id
  GROUP BY sales.order_id
)
, orders_operational AS (
  SELECT
    orders.*
    , orders.margin + shipping.shipping_fee - shipping.log_cost - shipping.ship_cost AS operational_margin
  FROM orders
  LEFT JOIN shipping
    ON orders.order_id = shipping.order_id
)
SELECT
  CASE
    WHEN nb_lines = 1 THEN '1. single'
    WHEN nb_lines <= 5 THEN '2. 2-5'
    WHEN nb_lines <= 10 THEN '3. 6-10'
    WHEN nb_lines <= 20 THEN '4. 11-20'
    ELSE '5. 21+'
  END AS basket_size
  , COUNT(*) AS nb_orders
  , ROUND(AVG(turnover), 2) AS average_basket
  , ROUND(AVG(operational_margin), 2) AS average_operational_margin
  , ROUND(100 * COUNT(*) FILTER (WHERE operational_margin < 0) / COUNT(*), 2) AS pct_loss_orders
FROM orders_operational
GROUP BY basket_size
ORDER BY basket_size;
