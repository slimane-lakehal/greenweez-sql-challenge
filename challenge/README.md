# Greenweez: Joins & Aggregations, hard mode 🌶️

[Greenweez](https://www.greenweez.com) is a French online shop for organic and eco-friendly products. You have:

- **sales** from April to September 2021 (about 1.4 million rows)
- **website visits** from June to September 2021 (about 1.9 million rows)

Your job is to answer business questions. Be careful: **a query can run and still give a wrong answer**. Always check that your numbers make sense.

## ⚙️ Setup

From this folder, open the database:

```bash
duckdb -ui greenweez.duckdb
```

Write each answer in its `.sql` file (one query per file). Then test it:

```bash
pytest -k q1          # one question
pytest                # all questions
```

> ⚠️ If the tests say the database is locked, close the DuckDB UI (type `.exit` in the terminal) and run them again.

Stuck? The [solutions](../solution/README.md) have a hint for each question. Try on your own first.

## 🔎 0. Explore the tables (don't skip this)

There are 5 tables: `sales`, `products`, `shipping`, `web_orders` and `sessions`. A **session** is one visit to the website.

Use queries to answer these questions:

1. In each table, what is **one row**? For example: one order, or one product in an order?
2. Which column (or columns) is different on every row?
3. Which columns do the tables have **in common**? These are the columns you can join on.
4. When you join two tables, does every row find a match? Can one row match **several** rows?

Write down your answers. They will help you a lot with the next questions.

## 📏 Definitions and rules

| Word | Meaning |
|---|---|
| turnover | the money from sales: the `revenue` column of the `sales` table. Always use this one |
| purchase cost | `quantity` × `purchase_price` |
| margin | turnover − purchase cost |
| operational margin | margin + `shipping_fee` − `log_cost` − `ship_cost` |

- `shipping_fee` is paid by the customer. `log_cost` (preparing the parcel) and `ship_cost` (sending it) are paid by Greenweez.
- Return **exactly** the columns listed, with the same names, in the same order.
- `month` is the month number (4 to 9).
- Round averages, percentages and ratios to **2 decimals**. Only round the final result.
- Percentages go from 0 to 100.
- You can use any SQL you know, including subqueries and CTEs (`WITH`).

---

## 🟢 Level 1

### Q1. Monthly numbers → `q1_monthly_kpis.sql`

For each month, find:

- the number of orders
- the number of different products sold
- the turnover
- the average basket (the average turnover **per order**)

Columns: `month`, `nb_orders`, `nb_products`, `turnover`, `average_basket`

Sort by `month`.

### Q2. Products that lose money → `q2_money_losers.sql`

Some products have a **negative total margin**. Keep only those with **at least 10 units sold**. Return the 10 products that lose the most money.

`margin_rate` is the margin as a percentage of the turnover. Your query must not fail if a product has a turnover of 0.

Columns: `product_id`, `qty`, `turnover`, `margin`, `margin_rate`

Sort from the biggest loss to the smallest, then by `product_id`.

---

## 🟠 Level 2

### Q3. Do small orders lose money? → `q3_basket_size.sql`

The operations team thinks that small orders cost more than they earn.

Put each order in a group, based on its **number of products** (its number of rows in `sales`). Use these names: `1. single`, `2. 2-5`, `3. 6-10`, `4. 11-20`, `5. 21+`.

For each group, find:

- the number of orders
- the average basket
- the average operational margin per order
- the percentage of orders with a negative operational margin

Columns: `basket_size`, `nb_orders`, `average_basket`, `average_operational_margin`, `pct_loss_orders`

Sort by `basket_size`.

💬 In a SQL comment, give your answer to the operations team in 2 sentences.

### Q4. Can we trust web tracking? → `q4_tracking_audit.sql`

Two tools record the orders: the sales system (`sales`) and the website tracking tool (`web_orders`). Do they agree?

Only compare the **months that both tables have**. Give each order one `status`:

| status | meaning |
|---|---|
| `web_only` | only in `web_orders` |
| `sales_only` | only in `sales` |
| `both_no_amount` | in both, but `web_orders` has no amount |
| `both_match` | in both, and the difference between the amounts is €1 or less |
| `both_mismatch` | in both, and the difference is more than €1 |

For each status, find the number of orders, the total amount from `sales` and the total amount from `web_orders`. If there is no amount to add, keep `NULL`. You may not find all 5 statuses in the data: only return the ones you find.

Columns: `status`, `nb_orders`, `sales_turnover`, `web_turnover`

Sort by `status`.

💬 Should the marketing team use the amounts from web tracking? Why?

### Q5. Which marketing channel works best? → `q5_channel_performance.sql`

`channel_grouping` tells you how a visitor came to the website. For each channel, find:

- the number of sessions
- the number of orders in `web_orders` linked to these sessions
- the conversion rate: the percentage of sessions with an order
- the turnover **per 1,000 sessions**
- the operational margin **per 1,000 sessions**

Take the amounts from `sales`, not from web tracking. If an order is in `web_orders` but not in `sales`, count it as an order, but it adds no turnover and no margin.

Columns: `channel_grouping`, `nb_sessions`, `nb_orders`, `conversion_rate`, `turnover_per_1000_sessions`, `margin_per_1000_sessions`

Sort by `margin_per_1000_sessions`, highest first.

💬 What percentage of the orders in `web_orders` can you link to a channel? Does this change how much you trust your results?

---

## 🔴 Level 3

### Q6. Products bought together → `q6_bought_together.sql`

Find the 10 pairs of products that are most often **in the same order**.

- Each pair must appear only once: (A, B) and (B, A) are the same pair.
- A product cannot make a pair with itself.
- `product_a` must be the smaller id of the two.

Columns: `product_a`, `product_b`, `orders_together`

Sort by `orders_together` (highest first), then `product_a`, then `product_b`.

### Q7. Which products really go together? → `q7_lift.sql`

Two very popular products are often in the same order, even if they have nothing in common. A number called **lift** helps you fix this:

> lift = share of orders with A **and** B ÷ (share of orders with A × share of orders with B)

A "share of orders" is a number of orders divided by the total number of orders.

- A lift of 1 means the two products are not linked.
- A lift of 10 means they are bought together 10 times more often than if it was just luck.

Only keep pairs bought together in **at least 200 orders**. Return the 10 pairs with the highest lift. `orders_a` is the number of orders with product A, and `orders_b` is the number of orders with product B.

Columns: `product_a`, `product_b`, `orders_together`, `orders_a`, `orders_b`, `lift`

Sort by `lift` (highest first), then `product_a`, then `product_b`.

💬 Why do we need a minimum number of orders? Change 200 to 5 and look at the results.

---

## 🟣 Boss level

### Q8. Best product of each month → `q8_monthly_champions.sql`

For each month, which product made the **most margin**? What percentage of the month's total margin does it represent? If several products are first, return all of them.

🚫 **Don't use window functions** (no `OVER`, no `QUALIFY`). If you don't know what they are, that's fine: you only need joins and aggregations.

Columns: `month`, `product_id`, `margin`, `pct_of_month_margin`

Sort by `month`, then `product_id`.

---

## 🧠 Open question (no tests)

Find **one** interesting result in this data that you would show to the boss of Greenweez. Write the query. Then, in 3 sentences, explain what you would do about it and what the data **cannot** tell you.
