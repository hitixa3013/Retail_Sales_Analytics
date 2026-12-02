-- Select retail data warehouse

USE Retail_DW;
GO

-- Verify staging table record counts

SELECT 'StgProduct' AS Table_Name,
       COUNT(*) AS Total_Records
FROM dbo.StgProduct

UNION ALL

SELECT 'StgStore', COUNT(*)
FROM dbo.StgStore

UNION ALL

SELECT 'StgSales', COUNT(*)
FROM dbo.StgSales;

-- View loaded staging data

SELECT * FROM dbo.StgProduct;

SELECT * FROM dbo.StgStore;

SELECT * FROM dbo.StgSales;

-- Load product dimension table

INSERT INTO dbo.DimProduct (
    product_id,
    product_name,
    category,
    unit_price
)
SELECT
    s.product_id,
    s.product_name,
    s.category,
    s.unit_price
FROM dbo.StgProduct s
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.DimProduct d
    WHERE d.product_id = s.product_id
);

-- Verify product dimension data

SELECT * FROM dbo.DimProduct;

SELECT COUNT(*) AS Total_Products
FROM dbo.DimProduct;

-- Load store dimension table

INSERT INTO dbo.DimStore (
    store_id,
    store_name,
    city
)
SELECT
    s.store_id,
    s.store_name,
    s.city
FROM dbo.StgStore s
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.DimStore d
    WHERE d.store_id = s.store_id
);

-- Verify store dimension data

SELECT * FROM dbo.DimStore;

-- Load date dimension table

INSERT INTO dbo.DimDate (
    date_key,
    full_date,
    day,
    month,
    month_name,
    quarter,
    year,
    day_name
)
SELECT DISTINCT
    CONVERT(INT, CONVERT(CHAR(8), sale_date, 112)),
    sale_date,
    DAY(sale_date),
    MONTH(sale_date),
    DATENAME(MONTH, sale_date),
    DATEPART(QUARTER, sale_date),
    YEAR(sale_date),
    DATENAME(WEEKDAY, sale_date)
FROM dbo.StgSales s
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.DimDate d
    WHERE d.full_date = s.sale_date
);

-- Verify dimension table record counts

SELECT 'DimProduct' AS Table_Name,
       COUNT(*) AS Total_Records
FROM dbo.DimProduct

UNION ALL

SELECT 'DimStore', COUNT(*)
FROM dbo.DimStore

UNION ALL

SELECT 'DimDate', COUNT(*)
FROM dbo.DimDate;

-- Check missing dimension mappings

SELECT s.sale_id
FROM dbo.StgSales s
LEFT JOIN dbo.DimProduct p
    ON s.product_id = p.product_id
LEFT JOIN dbo.DimStore st
    ON s.store_id = st.store_id
LEFT JOIN dbo.DimDate d
    ON s.sale_date = d.full_date
WHERE p.product_key IS NULL
   OR st.store_key IS NULL
   OR d.date_key IS NULL;

   -- Load sales fact table

INSERT INTO dbo.FactSales (
    sale_id,
    order_id,
    date_key,
    product_key,
    store_key,
    quantity,
    unit_price,
    gross_amount,
    discount_amount,
    discount_percentage,
    sales_amount
)
SELECT
    s.sale_id,
    s.order_id,
    d.date_key,
    p.product_key,
    st.store_key,
    s.quantity,
    s.unit_price,
    s.gross_amount,
    s.discount_amount,
    s.discount_percentage,
    s.sales_amount
FROM dbo.StgSales s
INNER JOIN dbo.DimProduct p
    ON s.product_id = p.product_id
INNER JOIN dbo.DimStore st
    ON s.store_id = st.store_id
INNER JOIN dbo.DimDate d
    ON s.sale_date = d.full_date
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.FactSales f
    WHERE f.sale_id = s.sale_id
);

-- Verify fact table records

SELECT * FROM dbo.FactSales;

SELECT COUNT(*) AS Total_Sales
FROM dbo.FactSales;

-- Verify final warehouse record counts

SELECT 'DimProduct' AS Table_Name,
       COUNT(*) AS Total_Records
FROM dbo.DimProduct

UNION ALL

SELECT 'DimStore', COUNT(*)
FROM dbo.DimStore

UNION ALL

SELECT 'DimDate', COUNT(*)
FROM dbo.DimDate

UNION ALL

SELECT 'FactSales', COUNT(*)
FROM dbo.FactSales;

-- Compare staging and fact table record counts

SELECT
    (SELECT COUNT(*) FROM dbo.StgSales) AS Staging_Count,
    (SELECT COUNT(*) FROM dbo.FactSales) AS Fact_Count,
    (SELECT COUNT(*) FROM dbo.StgSales) -
    (SELECT COUNT(*) FROM dbo.FactSales) AS Difference;

    -- Reconcile staging and warehouse revenue

SELECT
    (SELECT SUM(sales_amount) FROM dbo.StgSales)
        AS Staging_Revenue,
    (SELECT SUM(sales_amount) FROM dbo.FactSales)
        AS Warehouse_Revenue,
    (SELECT SUM(sales_amount) FROM dbo.StgSales) -
    (SELECT SUM(sales_amount) FROM dbo.FactSales)
        AS Difference;

-- Check duplicate sale IDs

SELECT sale_id, COUNT(*) AS Total
FROM dbo.FactSales
GROUP BY sale_id
HAVING COUNT(*) > 1;

-- Validate sales amount after discount

SELECT *
FROM dbo.FactSales
WHERE ABS(gross_amount - discount_amount - sales_amount) > 0.01
   OR ABS(quantity * unit_price - gross_amount) > 0.01;

