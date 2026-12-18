-- 01_schema_and_indexes.sql
-- Star Schema DDL and Performance Indexes for Retail Analytics (SQLite)

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS dim_date (
    date_key     TEXT PRIMARY KEY,
    year         INTEGER NOT NULL,
    quarter      TEXT NOT NULL,
    month        INTEGER NOT NULL,
    month_name   TEXT NOT NULL,
    week_of_year INTEGER NOT NULL,
    day_name     TEXT NOT NULL,
    is_weekend   INTEGER NOT NULL CHECK (is_weekend IN (0, 1))
);

CREATE TABLE IF NOT EXISTS dim_store (
    store_id   INTEGER PRIMARY KEY,
    store_name TEXT NOT NULL,
    city       TEXT NOT NULL,
    store_type TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_product (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category     TEXT NOT NULL,
    unit_price   REAL NOT NULL CHECK (unit_price >= 0),
    unit_cost    REAL NOT NULL CHECK (unit_cost >= 0)
);

CREATE TABLE IF NOT EXISTS dim_customer (
    customer_id INTEGER PRIMARY KEY,
    gender      TEXT NOT NULL,
    age         INTEGER NOT NULL CHECK (age BETWEEN 18 AND 100),
    age_group   TEXT NOT NULL,
    city        TEXT NOT NULL,
    signup_date TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS fact_sales (
    sale_id      INTEGER PRIMARY KEY,
    order_id     INTEGER NOT NULL,
    order_date   TEXT NOT NULL,
    store_id     INTEGER NOT NULL,
    product_id   INTEGER NOT NULL,
    customer_id  INTEGER NOT NULL,
    quantity     INTEGER NOT NULL CHECK (quantity > 0),
    discount_pct INTEGER NOT NULL CHECK (discount_pct BETWEEN 0 AND 100),
    channel      TEXT NOT NULL CHECK (channel IN ('In-Store', 'Online')),
    revenue      REAL NOT NULL CHECK (revenue >= 0),
    cost         REAL NOT NULL CHECK (cost >= 0),
    profit       REAL NOT NULL,
    FOREIGN KEY (order_date)  REFERENCES dim_date(date_key),
    FOREIGN KEY (store_id)    REFERENCES dim_store(store_id),
    FOREIGN KEY (product_id)  REFERENCES dim_product(product_id),
    FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id)
);

CREATE TABLE IF NOT EXISTS fact_returns (
    return_id     INTEGER PRIMARY KEY,
    order_id      INTEGER NOT NULL,
    product_id    INTEGER NOT NULL,
    return_date   TEXT NOT NULL,
    return_reason TEXT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id)
);

CREATE TABLE IF NOT EXISTS fact_inventory (
    store_id      INTEGER NOT NULL,
    product_id    INTEGER NOT NULL,
    stock_qty     INTEGER NOT NULL CHECK (stock_qty >= 0),
    reorder_level INTEGER NOT NULL CHECK (reorder_level >= 0),
    PRIMARY KEY (store_id, product_id),
    FOREIGN KEY (store_id)   REFERENCES dim_store(store_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id)
);

CREATE TABLE IF NOT EXISTS churn_scores (
    customer_id       INTEGER PRIMARY KEY,
    orders            INTEGER NOT NULL,
    total_spend       REAL NOT NULL,
    recency_days      INTEGER NOT NULL,
    churn_probability REAL NOT NULL,
    risk_band         TEXT NOT NULL,
    churned           INTEGER NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id)
);

CREATE TABLE IF NOT EXISTS forecast (
    series     TEXT NOT NULL,
    week_start TEXT NOT NULL,
    type       TEXT NOT NULL,
    revenue    REAL NOT NULL
);

-- Indexes for fast analytical joins & time-series filtering
CREATE INDEX IF NOT EXISTS idx_sales_date     ON fact_sales(order_date);
CREATE INDEX IF NOT EXISTS idx_sales_customer ON fact_sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_store    ON fact_sales(store_id);
CREATE INDEX IF NOT EXISTS idx_sales_product  ON fact_sales(product_id);
CREATE INDEX IF NOT EXISTS idx_sales_order    ON fact_sales(order_id);
CREATE INDEX IF NOT EXISTS idx_returns_op     ON fact_returns(order_id, product_id);
