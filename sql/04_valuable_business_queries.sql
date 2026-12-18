-- 04_valuable_business_queries.sql
-- High-Value Business Analytics Queries (CTEs, Window Functions, Joins)

-- Q1. Executive KPIs Summary
SELECT
    ROUND(SUM(revenue), 0) AS total_revenue,
    ROUND(SUM(profit), 0) AS total_profit,
    ROUND(SUM(profit) * 100.0 / SUM(revenue), 2) AS profit_margin_pct,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 0) AS avg_order_value,
    COUNT(DISTINCT customer_id) AS active_customers
FROM fact_sales;

-- Q2. Monthly Revenue & Month-over-Month (MoM) Growth % using LAG()
WITH monthly AS (
    SELECT
        strftime('%Y-%m', order_date) AS year_month,
        ROUND(SUM(revenue), 0) AS revenue,
        ROUND(SUM(profit), 0) AS profit
    FROM fact_sales
    GROUP BY strftime('%Y-%m', order_date)
)
SELECT
    year_month,
    revenue,
    profit,
    LAG(revenue) OVER (ORDER BY year_month) AS prev_month_revenue,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY year_month)) * 100.0 /
          NULLIF(LAG(revenue) OVER (ORDER BY year_month), 0), 2) AS mom_growth_pct
FROM monthly
ORDER BY year_month;

-- Q3. Top 3 Products by Revenue in Each Category (DENSE_RANK Window Function)
WITH prod_rev AS (
    SELECT
        p.category,
        p.product_name,
        ROUND(SUM(f.revenue), 0) AS total_revenue,
        ROUND(SUM(f.profit) * 100.0 / SUM(f.revenue), 2) AS margin_pct
    FROM fact_sales f
    JOIN dim_product p ON f.product_id = p.product_id
    GROUP BY p.category, p.product_name
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS cat_rank
    FROM prod_rev
)
SELECT category, cat_rank, product_name, total_revenue, margin_pct
FROM ranked
WHERE cat_rank <= 3
ORDER BY category, cat_rank;

-- Q4. City Performance & Revenue Share %
SELECT
    s.city,
    COUNT(DISTINCT s.store_id) AS store_count,
    ROUND(SUM(f.revenue), 0) AS total_revenue,
    ROUND(SUM(f.profit) * 100.0 / SUM(f.revenue), 2) AS margin_pct,
    ROUND(SUM(f.revenue) * 100.0 / SUM(SUM(f.revenue)) OVER (), 2) AS revenue_share_pct
FROM fact_sales f
JOIN dim_store s ON f.store_id = s.store_id
GROUP BY s.city
ORDER BY total_revenue DESC;

-- Q5. Discount Tier Impact on Profit Margin
SELECT
    discount_pct,
    COUNT(*) AS line_items,
    ROUND(SUM(revenue), 0) AS total_revenue,
    ROUND(SUM(profit), 0) AS total_profit,
    ROUND(SUM(profit) * 100.0 / SUM(revenue), 2) AS profit_margin_pct
FROM fact_sales
GROUP BY discount_pct
ORDER BY discount_pct;

-- Q6. High-Risk Churn Win-Back Priority List (Top 20 High-Spend At-Risk Customers)
SELECT
    c.customer_id,
    c.city,
    c.age_group,
    cs.orders,
    ROUND(cs.total_spend, 0) AS total_spend,
    cs.recency_days,
    ROUND(cs.churn_probability, 3) AS churn_probability,
    cs.risk_band
FROM churn_scores cs
JOIN dim_customer c ON cs.customer_id = c.customer_id
WHERE cs.risk_band = 'High risk'
ORDER BY cs.total_spend DESC
LIMIT 20;

-- Q7. Return Rate & Top Return Reasons by Product Category
SELECT
    p.category,
    r.return_reason,
    COUNT(*) AS return_count
FROM fact_returns r
JOIN dim_product p ON r.product_id = p.product_id
GROUP BY p.category, r.return_reason
ORDER BY p.category, return_count DESC;

-- Q8. Critical Inventory Alerts Prioritized by Sales Velocity
WITH sku_velocity AS (
    SELECT
        store_id,
        product_id,
        SUM(quantity) AS total_units_sold
    FROM fact_sales
    GROUP BY store_id, product_id
)
SELECT
    s.store_name,
    s.city,
    p.product_name,
    p.category,
    i.stock_qty,
    i.reorder_level,
    COALESCE(v.total_units_sold, 0) AS units_sold_history
FROM fact_inventory i
JOIN dim_store s   ON i.store_id = s.store_id
JOIN dim_product p ON i.product_id = p.product_id
LEFT JOIN sku_velocity v ON i.store_id = v.store_id AND i.product_id = v.product_id
WHERE i.stock_qty < i.reorder_level
ORDER BY i.stock_qty ASC, units_sold_history DESC
LIMIT 20;

-- Q9. Market Basket Analysis: Top 10 Product Pairs Bought Together in Same Order
SELECT
    p1.product_name AS product_a,
    p2.product_name AS product_b,
    COUNT(*) AS times_bought_together
FROM fact_sales a
JOIN fact_sales b
    ON a.order_id = b.order_id
   AND a.product_id < b.product_id
JOIN dim_product p1 ON a.product_id = p1.product_id
JOIN dim_product p2 ON b.product_id = p2.product_id
GROUP BY p1.product_name, p2.product_name
ORDER BY times_bought_together DESC
LIMIT 10;
