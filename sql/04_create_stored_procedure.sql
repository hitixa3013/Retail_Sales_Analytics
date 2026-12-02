-- Select retail data warehouse

USE Retail_DW;
GO

-- Create warehouse loading stored procedure

CREATE OR ALTER PROCEDURE dbo.usp_Load_Retail_Warehouse
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Load product dimension

        INSERT INTO dbo.DimProduct (
            product_id, product_name,
            category, unit_price
        )
        SELECT
            s.product_id, s.product_name,
            s.category, s.unit_price
        FROM dbo.StgProduct s
        WHERE NOT EXISTS (
            SELECT 1
            FROM dbo.DimProduct d
            WHERE d.product_id = s.product_id
        );

        -- Load store dimension

        INSERT INTO dbo.DimStore (
            store_id, store_name, city
        )
        SELECT
            s.store_id, s.store_name, s.city
        FROM dbo.StgStore s
        WHERE NOT EXISTS (
            SELECT 1
            FROM dbo.DimStore d
            WHERE d.store_id = s.store_id
        );

        -- Load date dimension

        INSERT INTO dbo.DimDate (
            date_key, full_date, day,
            month, month_name, quarter,
            year, day_name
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

        -- Validate dimension mappings

        IF EXISTS (
            SELECT 1
            FROM dbo.StgSales s
            LEFT JOIN dbo.DimProduct p
                ON s.product_id = p.product_id
            LEFT JOIN dbo.DimStore st
                ON s.store_id = st.store_id
            LEFT JOIN dbo.DimDate d
                ON s.sale_date = d.full_date
            WHERE p.product_key IS NULL
               OR st.store_key IS NULL
               OR d.date_key IS NULL
        )
        BEGIN
            THROW 50001, 'Missing dimension mapping.', 1;
        END;

        -- Load sales fact table

        INSERT INTO dbo.FactSales (
            sale_id, order_id, date_key,
            product_key, store_key, quantity,
            unit_price, gross_amount,
            discount_amount, discount_percentage,
            sales_amount
        )
        SELECT
            s.sale_id, s.order_id, d.date_key,
            p.product_key, st.store_key,
            s.quantity, s.unit_price,
            s.gross_amount, s.discount_amount,
            s.discount_percentage, s.sales_amount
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

        COMMIT TRANSACTION;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO

-- Test warehouse loading stored procedure

EXEC dbo.usp_Load_Retail_Warehouse;

-- Verify warehouse record counts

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

-- Grant stored procedure execution permission

GRANT EXECUTE
ON OBJECT::dbo.usp_Load_Retail_Warehouse
TO retail_adf_user;


