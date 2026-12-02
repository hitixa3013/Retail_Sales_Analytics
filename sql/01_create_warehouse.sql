-- Select retail data warehouse

USE Retail_DW;
GO

-- Create product dimension table

CREATE TABLE DimProduct (
    product_key INT IDENTITY(1,1) PRIMARY KEY,
    product_id VARCHAR(20) NOT NULL UNIQUE,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(100) NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL
);

-- Create store dimension table

CREATE TABLE DimStore (
    store_key INT IDENTITY(1,1) PRIMARY KEY,
    store_id VARCHAR(20) NOT NULL UNIQUE,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL
);

-- Create date dimension table

CREATE TABLE DimDate (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    quarter INT NOT NULL,
    year INT NOT NULL,
    day_name VARCHAR(20) NOT NULL
);

-- Create sales fact table

CREATE TABLE FactSales (
    sale_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    date_key INT NOT NULL,
    product_key INT NOT NULL,
    store_key INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL,
    gross_amount DECIMAL(14,2) NOT NULL,
    discount_amount DECIMAL(14,2) NOT NULL,
    discount_percentage DECIMAL(5,2) NOT NULL,
    sales_amount DECIMAL(14,2) NOT NULL,

    FOREIGN KEY (date_key)
        REFERENCES DimDate(date_key),

    FOREIGN KEY (product_key)
        REFERENCES DimProduct(product_key),

    FOREIGN KEY (store_key)
        REFERENCES DimStore(store_key)
);

-- Verify all warehouse tables

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;