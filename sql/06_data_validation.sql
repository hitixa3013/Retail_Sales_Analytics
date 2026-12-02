USE Retail_DW;
GO

-- Record count validation

SELECT 'StgProduct' AS Table_Name,
       COUNT(*) AS Total_Records
FROM dbo.StgProduct

UNION ALL

SELECT 'StgStore', COUNT(*)
FROM dbo.StgStore

UNION ALL

SELECT 'StgSales', COUNT(*)
FROM dbo.StgSales

UNION ALL

SELECT 'DimProduct', COUNT(*)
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

-- Check staging table duplicates

SELECT sale_id, COUNT(*) AS Duplicate_Count
FROM dbo.StgSales
GROUP BY sale_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS Duplicate_Count
FROM dbo.StgProduct
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT store_id, COUNT(*) AS Duplicate_Count
FROM dbo.StgStore
GROUP BY store_id
HAVING COUNT(*) > 1;

-- Check warehouse duplicates

SELECT sale_id, COUNT(*) AS Duplicate_Count
FROM dbo.FactSales
GROUP BY sale_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS Duplicate_Count
FROM dbo.DimProduct
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT store_id, COUNT(*) AS Duplicate_Count
FROM dbo.DimStore
GROUP BY store_id
HAVING COUNT(*) > 1;

SELECT full_date, COUNT(*) AS Duplicate_Count
FROM dbo.DimDate
GROUP BY full_date
HAVING COUNT(*) > 1;


-- Check NULL values in staging tables

SELECT *
FROM dbo.StgSales
WHERE sale_id IS NULL
   OR order_id IS NULL
   OR sale_date IS NULL
   OR product_id IS NULL
   OR store_id IS NULL
   OR quantity IS NULL
   OR unit_price IS NULL
   OR sales_amount IS NULL
   OR gross_amount IS NULL
   OR discount_amount IS NULL
   OR discount_percentage IS NULL;

SELECT *
FROM dbo.StgProduct
WHERE product_id IS NULL
   OR product_name IS NULL
   OR category IS NULL
   OR unit_price IS NULL;

SELECT *
FROM dbo.StgStore
WHERE store_id IS NULL
   OR store_name IS NULL
   OR city IS NULL;


   -- Check NULL values in warehouse tables

SELECT *
FROM dbo.FactSales
WHERE sale_id IS NULL
   OR order_id IS NULL
   OR date_key IS NULL
   OR product_key IS NULL
   OR store_key IS NULL
   OR quantity IS NULL
   OR unit_price IS NULL
   OR sales_amount IS NULL
   OR gross_amount IS NULL
   OR discount_amount IS NULL
   OR discount_percentage IS NULL;

SELECT *
FROM dbo.DimProduct
WHERE product_id IS NULL
   OR product_name IS NULL
   OR category IS NULL
   OR unit_price IS NULL;

SELECT *
FROM dbo.DimStore
WHERE store_id IS NULL
   OR store_name IS NULL
   OR city IS NULL;

SELECT *
FROM dbo.DimDate
WHERE date_key IS NULL
   OR full_date IS NULL
   OR day IS NULL
   OR month IS NULL
   OR month_name IS NULL
   OR quarter IS NULL
   OR year IS NULL
   OR day_name IS NULL;


   -- Check invalid product IDs in staging

SELECT s.*
FROM dbo.StgSales s
LEFT JOIN dbo.StgProduct p
    ON s.product_id = p.product_id
WHERE p.product_id IS NULL;


-- Check invalid store IDs in staging

SELECT s.*
FROM dbo.StgSales s
LEFT JOIN dbo.StgStore st
    ON s.store_id = st.store_id
WHERE st.store_id IS NULL;


-- Check invalid product keys

SELECT f.*
FROM dbo.FactSales f
LEFT JOIN dbo.DimProduct p
    ON f.product_key = p.product_key
WHERE p.product_key IS NULL;


-- Check invalid store keys

SELECT f.*
FROM dbo.FactSales f
LEFT JOIN dbo.DimStore s
    ON f.store_key = s.store_key
WHERE s.store_key IS NULL;


-- Check invalid date keys

SELECT f.*
FROM dbo.FactSales f
LEFT JOIN dbo.DimDate d
    ON f.date_key = d.date_key
WHERE d.date_key IS NULL;


-- Validate gross amount

SELECT *
FROM dbo.FactSales
WHERE ABS(gross_amount - (quantity * unit_price)) > 0.01;

-- Validate discount amount

SELECT *
FROM dbo.FactSales
WHERE ABS(discount_amount - (gross_amount - sales_amount)) > 0.01;

-- Validate net sales amount

SELECT *
FROM dbo.FactSales
WHERE ABS(sales_amount - (gross_amount - discount_amount)) > 0.01;

-- Validate discount percentage

SELECT *
FROM dbo.FactSales
WHERE ABS(
    discount_percentage -
    ROUND(discount_amount * 100.0 /
    NULLIF(gross_amount, 0), 2)
) > 0.05;

-- Check invalid numerical values

SELECT *
FROM dbo.FactSales
WHERE quantity <= 0
   OR unit_price <= 0
   OR gross_amount <= 0
   OR sales_amount < 0
   OR discount_amount < 0
   OR discount_amount > gross_amount
   OR discount_percentage < 0
   OR discount_percentage > 100;


-- Validate Power BI business KPIs

SELECT
    SUM(sales_amount) AS Total_Revenue,
    COUNT(DISTINCT order_id) AS Total_Orders,
    SUM(quantity) AS Total_Units_Sold,

    ROUND(SUM(sales_amount) /
        NULLIF(COUNT(DISTINCT order_id), 0), 2)
        AS Average_Order_Value,

    SUM(discount_amount) AS Total_Discount,
    SUM(gross_amount) AS Gross_Revenue,

    ROUND(SUM(discount_amount) * 100.0 /
        NULLIF(SUM(gross_amount), 0), 2)
        AS Discount_Rate,

    COUNT(DISTINCT product_key) AS Products_Sold,

    ROUND(SUM(sales_amount) /
        NULLIF(SUM(quantity), 0), 2)
        AS Average_Selling_Price,

    COUNT(DISTINCT store_key) AS Active_Stores,

    ROUND(SUM(sales_amount) /
        NULLIF(COUNT(DISTINCT date_key), 0), 2)
        AS Average_Daily_Revenue,

    ROUND(SUM(sales_amount) /
        NULLIF(COUNT(DISTINCT store_key), 0), 2)
        AS Revenue_Per_Store,

    ROUND(SUM(quantity) * 1.0 /
        NULLIF(COUNT(DISTINCT order_id), 0), 2)
        AS Average_Units_Per_Order

FROM dbo.FactSales;

