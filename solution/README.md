# Solutions 🔓

> ✋ **Try first.** You learn the most when you are stuck. If you need help, only read the part for your question. Read the 💡 hint before you open the query.

Each solution is in the `.sql` file with the same name as yours. Your query can be different and still be right: if the tests pass, you're good.

---

## 🔎 0. Explore the tables

| Table | One row is | Different on every row |
|---|---|---|
| `sales` | one product in one order | `order_id` + `product_id` |
| `products` | one product | `product_id` |
| `shipping` | one order | `order_id` |
| `web_orders` | one order recorded by web tracking | `order_id` |
| `sessions` | one visit to the website | `session_id` |

Columns you can join on:

| Tables | Column |
|---|---|
| `sales` and `products` | `product_id` |
| `sales` and `shipping` | `order_id` |
| `sales` and `web_orders` | `order_id` |
| `web_orders` and `sessions` | `session_id` |

Not every row finds a match:

- Every sale has a product and a shipping row. One shipping row has no sale.
- `sales` and `web_orders` don't cover the same months. Some orders in `web_orders` are not in `sales`.
- Many orders in `web_orders` have no `session_id`. Most sessions have no order.

A good habit: before you join two tables, check what one row is in **each** table.

---

## Q1. Monthly numbers

💡 **Hint:** what is one row of `sales`?

[Query](q1_monthly_kpis.sql)

`AVG(revenue)` gives the average per **row**, so per product in an order. Over all months, it is about €9. The average per **order** is more than €70 every month. To get it, divide the turnover by the number of **different** orders: `COUNT(DISTINCT order_id)`.

## Q2. Products that lose money

💡 **Hint:** do you want to filter the rows of `sales`, or the totals of each product?

[Query](q2_money_losers.sql)

- Both conditions use totals per product, so they go in `HAVING`. `WHERE` filters rows before the totals.
- `purchase_price` is the price of one unit: multiply it by `quantity`.
- `NULLIF(x, 0)` returns `NULL` when `x` is 0. This way, you never divide by 0.

## Q3. Do small orders lose money?

💡 **Hint:** find the total of `shipping_fee` before and after your join. Is it the same?

[Query](q3_basket_size.sql)

This is the big trap. `shipping` has one row per order, but `sales` can have many rows per order. If you join them directly, the shipping amounts are **repeated** on each row. For the orders in `sales`, you get **€3.20M** of shipping fees instead of **€0.52M**, and there is no error message!

The fix: first group `sales` to get **one row per order**. **Then** join `shipping`.

**Answer for the operations team:** on average, every group has a positive operational margin. So the data does not show that small orders lose money. But orders with one product lose money more often than orders with 21 products or more (3.7% against 0.35%). Be careful: this margin does not include all costs, such as advertising.

## Q4. Can we trust web tracking?

💡 **Hint:** you need to keep the rows with no match from **both** tables.

[Query](q4_tracking_audit.sql)

- A `FULL OUTER JOIN` keeps all the rows from both tables.
- Filter the dates of `sales` **before** the join (in the query, the `WITH` part does this). If you filter them in a `WHERE` after the join, you lose the `web_only` rows, because their sales date is `NULL`.
- The order of the lines in `CASE` matters: first check if an order is missing, then compare the amounts.
- There is no `sales_only` row: all the sales orders from these months are also in `web_orders`.

**Should marketing use the web tracking amounts?** Not to measure sales. 6,861 orders are only in `web_orders`. 43,871 orders are in both tables but have no web amount. When there is a web amount, most of the time it is more than €1 away from the sales amount. Two totals can look close even if many orders are different. The data does not tell us **why**: we should ask the team who manages the tracking.

## Q5. Which marketing channel works best?

💡 **Hint:** is your total number of sessions the same as the number of rows in `sessions`?

[Query](q5_channel_performance.sql)

- Start from `sessions` and use `LEFT JOIN`. With a simple `JOIN`, you lose the sessions with no order, and the conversion rate becomes 100%.
- Same trap as Q3: first group `sales` to get one row per order. If you don't, you count about 2.23M sessions instead of 1.86M.
- Use `COUNT(web.order_id)` to count orders. `COUNT(*)` also counts the sessions with no order.

**What it means:** only about 56% of the orders in `web_orders` have a session (61,826 out of 109,569). So the results for each channel are not complete.

"SEA branded" (paid ads shown when people search for the brand name) makes about 6 times more margin per session than "SEA non-branded". This does **not** prove that it is a better investment: we don't know the cost of the ads, and some of these people may have bought without the ad.

## Q6. Products bought together

💡 **Hint:** you can join a table to itself. For an order with 3 products, how many pairs should you get?

[Query](q6_bought_together.sql)

Join `sales` to `sales` on `order_id`. The condition `a.product_id < b.product_id` keeps each pair only once. With `<>`, you get every pair twice. An order with 3 products gives 3 pairs.

## Q7. Which products really go together?

💡 **Hint:** you need 3 counts: orders per pair, orders per product, and all orders.

[Query](q7_lift.sql)

- Count the orders per product using **all** the sales, not only the pairs you keep.
- The total is the number of different orders, not the number of rows.

**Why a minimum number of orders?** With a minimum of 5, each of the top 10 pairs was bought together only 5 to 9 times, and each of these products is in 14 orders or fewer. Their lift is higher than 10,000. With so few orders, it can easily be luck.

## Q8. Best product of each month

💡 **Hint:** first find the margin of each product for each month. Then find the best margin of each month. How can you get the product id back?

[Query](q8_monthly_champions.sql)

`MAX(margin)` gives you the best margin, but not the product. To find the product, join this result back to the margins per product. Join on the month **and** the margin. If you only join on the margin, a product could match the best margin of another month.

The same product (43944) is first in 5 months out of 6. But the best product is only about 1% of the month's margin, or less.

Later in the bootcamp, you will learn window functions. They make this query shorter.
