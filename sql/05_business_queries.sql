USE Retail_DW;
GO

-- Calculate overall business KPIs

SELECT
    SUM(sales_amount) AS Total_Revenue,
    COUNT(DISTINCT order_id) AS Total_Orders,
    SUM(quantity) AS Total_Units_Sold,
    SUM(discount_amount) AS Total_Discount,
    ROUND(
        SUM(sales_amount) /
        NULLIF(COUNT(DISTINCT order_id), 0), 2
    ) AS Average_Order_Value
FROM dbo.FactSales;

-- Daily revenue analysis

SELECT
    d.full_date AS Sale_Date,
    SUM(f.sales_amount) AS Daily_Revenue,
    COUNT(DISTINCT f.order_id) AS Total_Orders,
    SUM(f.quantity) AS Units_Sold
FROM dbo.FactSales f
INNER JOIN dbo.DimDate d
    ON f.date_key = d.date_key
GROUP BY d.full_date
ORDER BY d.full_date;

-- Monthly revenue analysis

SELECT
    d.year AS Sales_Year,
    d.month AS Month_Number,
    d.month_name AS Sales_Month,
    SUM(f.sales_amount) AS Monthly_Revenue,
    COUNT(DISTINCT f.order_id) AS Total_Orders,
    SUM(f.quantity) AS Units_Sold
FROM dbo.FactSales f
INNER JOIN dbo.DimDate d
    ON f.date_key = d.date_key
GROUP BY
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month;

-- Top 5 products by revenue

SELECT TOP 5
    p.product_id,
    p.product_name,
    p.category,
    SUM(f.quantity) AS Units_Sold,
    SUM(f.sales_amount) AS Total_Revenue
FROM dbo.FactSales f
INNER JOIN dbo.DimProduct p
    ON f.product_key = p.product_key
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY Total_Revenue DESC, p.product_id;

-- Store-wise sales analysis

SELECT
    s.store_id,
    s.store_name,
    s.city,
    SUM(f.sales_amount) AS Total_Revenue,
    COUNT(DISTINCT f.order_id) AS Total_Orders,
    SUM(f.quantity) AS Units_Sold
FROM dbo.FactSales f
INNER JOIN dbo.DimStore s
    ON f.store_key = s.store_key
GROUP BY
    s.store_id,
    s.store_name,
    s.city
ORDER BY Total_Revenue DESC;

-- Category-wise sales analysis

SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS Products_Sold,
    SUM(f.quantity) AS Units_Sold,
    SUM(f.sales_amount) AS Total_Revenue,
    SUM(f.discount_amount) AS Total_Discount
FROM dbo.FactSales f
INNER JOIN dbo.DimProduct p
    ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY Total_Revenue DESC;

