-- Select retail data warehouse

USE Retail_DW;
GO

-- Create product staging table

CREATE TABLE StgProduct (
    product_id VARCHAR(20),
    category VARCHAR(100),
    product_name VARCHAR(100),
    unit_price DECIMAL(12,2)
);

-- Create store staging table

CREATE TABLE StgStore (
    store_id VARCHAR(20),
    store_name VARCHAR(100),
    city VARCHAR(100)
);

-- Create sales staging table

CREATE TABLE StgSales (
    sale_id VARCHAR(20),
    order_id VARCHAR(20),
    sale_date DATE,
    product_id VARCHAR(20),
    store_id VARCHAR(20),
    quantity INT,
    unit_price DECIMAL(12,2),
    sales_amount DECIMAL(14,2),
    gross_amount DECIMAL(14,2),
    discount_amount DECIMAL(14,2),
    discount_percentage DECIMAL(5,2)
);

-- Verify staging and warehouse tables

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;