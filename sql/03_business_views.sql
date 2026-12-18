-- 03_business_views.sql
-- Reusable Analytical Views for BI, Reporting & Operations

DROP VIEW IF EXISTS vw_sales_enriched;
CREATE VIEW vw_sales_enriched AS
SELECT
    f.sale_id,
    f.order_id,
    f.order_date,
    d.year,
    d.quarter,
    d.month,
    d.month_name,
    d.day_name,
    d.is_weekend,
    f.channel,
    f.quantity,
    f.discount_pct,
    f.revenue,
    f.cost,
    f.profit,
    s.store_id,
    s.store_name,
    s.city AS store_city,
    s.store_type,
    p.product_id,
    p.product_name,
    p.category,
    c.customer_id,
    c.gender,
    c.age_group,
    c.city AS customer_city
FROM fact_sales f
JOIN dim_date d     ON f.order_date  = d.date_key
JOIN dim_store s    ON f.store_id    = s.store_id
JOIN dim_product p  ON f.product_id  = p.product_id
JOIN dim_customer c ON f.customer_id = c.customer_id;

DROP VIEW IF EXISTS vw_customer_rfm_sql;
CREATE VIEW vw_customer_rfm_sql AS
WITH max_dt AS (
    SELECT MAX(order_date) AS ref_date FROM fact_sales
),
base AS (
    SELECT
        f.customer_id,
        CAST(julianday(m.ref_date) - julianday(MAX(f.order_date)) + 1 AS INTEGER) AS recency_days,
        COUNT(DISTINCT f.order_id) AS frequency,
        ROUND(SUM(f.revenue), 2) AS monetary
    FROM fact_sales f
    CROSS JOIN max_dt m
    GROUP BY f.customer_id
),
scored AS (
    SELECT
        *,
        5 - NTILE(4) OVER (ORDER BY recency_days ASC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(4) OVER (ORDER BY monetary ASC) AS m_score
    FROM base
)
SELECT
    *,
    CASE
        WHEN (r_score + f_score + m_score) >= 10 THEN 'Champions'
        WHEN (r_score + f_score + m_score) >= 8  THEN 'Loyal'
        WHEN (r_score + f_score + m_score) >= 6  THEN 'Potential'
        ELSE 'At Risk'
    END AS segment
FROM scored;

DROP VIEW IF EXISTS vw_inventory_alerts;
CREATE VIEW vw_inventory_alerts AS
SELECT
    s.store_name,
    s.city,
    s.store_type,
    p.product_id,
    p.product_name,
    p.category,
    i.stock_qty,
    i.reorder_level,
    (i.reorder_level - i.stock_qty) AS units_short,
    CASE
        WHEN i.stock_qty = 0 THEN 'Out of Stock'
        WHEN i.stock_qty < i.reorder_level THEN 'Low Stock'
        ELSE 'Healthy'
    END AS stock_status
FROM fact_inventory i
JOIN dim_store s   ON i.store_id   = s.store_id
JOIN dim_product p ON i.product_id = p.product_id
WHERE i.stock_qty < i.reorder_level;
