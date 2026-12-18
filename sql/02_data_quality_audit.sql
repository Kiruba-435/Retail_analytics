-- 02_data_quality_audit.sql
-- Automated Data Quality & Integrity Audit Queries

-- 1. Row counts across all tables
SELECT 'dim_date' AS table_name, COUNT(*) AS row_count FROM dim_date
UNION ALL SELECT 'dim_store', COUNT(*) FROM dim_store
UNION ALL SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL SELECT 'fact_sales', COUNT(*) FROM fact_sales
UNION ALL SELECT 'fact_returns', COUNT(*) FROM fact_returns
UNION ALL SELECT 'fact_inventory', COUNT(*) FROM fact_inventory
UNION ALL SELECT 'churn_scores', COUNT(*) FROM churn_scores;

-- 2. Check for orphan foreign keys in fact_sales
SELECT
    SUM(CASE WHEN c.customer_id IS NULL THEN 1 ELSE 0 END) AS orphan_customers,
    SUM(CASE WHEN p.product_id  IS NULL THEN 1 ELSE 0 END) AS orphan_products,
    SUM(CASE WHEN s.store_id    IS NULL THEN 1 ELSE 0 END) AS orphan_stores,
    SUM(CASE WHEN d.date_key    IS NULL THEN 1 ELSE 0 END) AS orphan_dates
FROM fact_sales f
LEFT JOIN dim_customer c ON f.customer_id = c.customer_id
LEFT JOIN dim_product  p ON f.product_id  = p.product_id
LEFT JOIN dim_store    s ON f.store_id    = s.store_id
LEFT JOIN dim_date     d ON f.order_date  = d.date_key;

-- 3. Business rule violations in fact_sales
SELECT
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS invalid_qty,
    SUM(CASE WHEN revenue < 0 THEN 1 ELSE 0 END) AS negative_revenue,
    SUM(CASE WHEN discount_pct NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS invalid_discount,
    SUM(CASE WHEN ABS(profit - (revenue - cost)) > 0.05 THEN 1 ELSE 0 END) AS profit_mismatch
FROM fact_sales;

-- 4. Duplicate primary keys check
SELECT COUNT(*) - COUNT(DISTINCT sale_id) AS dup_sale_ids FROM fact_sales;
SELECT COUNT(*) - COUNT(DISTINCT customer_id) AS dup_customer_ids FROM dim_customer;
