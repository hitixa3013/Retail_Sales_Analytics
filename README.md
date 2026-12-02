# Retail Sales Analytics and Data Warehouse

An end-to-end batch data engineering project that ingests retail CSV files, transforms sales data, loads a SQL Server star schema and presents business insights in Power BI.

## Architecture

Source CSVs → Azure Blob Storage (source) → ADF ingestion → Blob Storage (raw) → local Python cleaning → Blob Storage (cleaned) → ADF staging load → SQL stored procedure → SQL Server warehouse → Power BI.

Python coordinates the two ADF pipeline runs. A self-hosted integration runtime connects ADF to local SQL Server. Power BI uses Import mode and is refreshed manually.

![Pipeline architecture](documentation/Pipeline_Architecture.png)

## Technologies

Python, Pandas, NumPy, Jupyter, Azure Blob Storage, Azure Data Factory, SQL Server Express, SSMS, PyODBC and Power BI Desktop.

## Project structure

| Folder | Purpose |
|---|---|
| data/source | Original sales, products and stores CSVs |
| data/raw | Ingested CSVs |
| data/cleaned | Transformed CSVs |
| python | Profiling, transformation, orchestration and validation notebooks |
| sql | Database setup, warehouse DDL, staging, loading, business queries and validation |
| adf | Exported ADF ARM configurations |
| powerbi | Retail_Sales_Analytics.pbix |
| documentation | Mapping, diagrams and project report |
| validation | Execution and reconciliation reports |

## Setup

1. Install Python, Jupyter, SQL Server Express, SSMS, Power BI Desktop and Microsoft ODBC Driver 17 or 18 for SQL Server.
2. Install Python dependencies with `python -m pip install -r requirements.txt`.
3. Configure an authorized Azure subscription, Blob Storage containers (`source`, `raw`, `cleaned`), ADF and a self-hosted integration runtime. Upload `sales.csv`, `products.csv` and `stores.csv` to `source`.
4. Review the SQL scripts before execution. Create `Retail_DW`, configure a dedicated SQL login securely, then execute `01_create_warehouse.sql` and `02_create_staging_tables.sql`. Create the warehouse loading procedure using `04_create_stored_procedure.sql` and grant the required execution permissions. `03_load_warehouse.sql` documents the manual loading approach; it is not required for each automated run.
5. Configure ADF linked services and datasets for your own environment. The exported ARM templates are configuration references; redeployment requires environment-specific parameters and credentials. Do not publish secrets.
6. Update Azure identifiers and local connection settings in the notebooks for your environment. The original local SQL instance is `localhost\\SQLEXPRESS`.

## Run the workflow

Open Jupyter in the project's `python` folder.

- `01_data_profiling.ipynb`: inspect source data and quality.
- `02_data_cleaning_transformation.ipynb`: clean and transform raw CSVs; invoked by the orchestration notebook.
- `03_azure_blob_integration.ipynb`: authenticate, run `pl_retail_ingestion`, download raw files, execute cleaning, upload cleaned files and run `pl_retail_load_staging`. Wait for successful completion of each stage. Check Azure costs before running.
- `04_data_validation.ipynb`: compare cleaned CSVs with the SQL warehouse and export reconciliation reports.
- Execute `05_business_queries.sql` and `06_data_validation.sql` in `Retail_DW` to inspect analytics and quality checks.
- Open the PBIX file, configure the SQL connection if needed and refresh manually.

The ADF master pipeline is an ingestion wrapper; it does not independently orchestrate the entire workflow.

## Warehouse model

`FactSales` has one row per `sale_id` and references `DimProduct`, `DimStore` and `DimDate` through foreign keys. Product and store surrogate keys are generated in SQL; date keys use YYYYMMDD.

![Star schema](documentation/Star_Schema.png)

## Business results

Baseline values observed in the project dashboards (unfiltered):

| Metric | Value |
|---|---:|
| Net revenue | 25,599.19 |
| Gross revenue | 27,116.52 |
| Discount | 1,517.33 |
| Distinct orders | 31 |
| Units sold | 249 |
| Average order value | 825.78 |
| Discount rate | 5.60% |
| Active stores | 4 |

Power BI pages: Sales Overview; Product & Discount Analysis; Store & Sales Performance.

## Validation

The workflow includes record counts, duplicate and null checks, referential integrity, monetary calculations, Python–SQL KPI reconciliation and sales record-level comparison. Inspect the generated CSV reports for actual pass/fail results after each run. Expected baseline: 80 sales rows, 10 products, 4 stores, 53 distinct sales dates, eight matching KPIs and zero missing or mismatched sales records.

## Assumptions and limitations

- Discounts are inferred from quantity × unit price minus recorded sales amount; this is not a confirmed retailer rule.
- The date dimension contains observed sales dates, so average daily revenue refers to active sales dates.
- Warehouse loading is primarily insert-only; existing record updates and deletes are not handled as a full change-data-capture process.
- This is a small batch learning project, not a production deployment. Authentication, local runtime availability and manual Power BI refresh are operational dependencies.
- Review notebooks, SQL scripts, ARM templates and outputs for credentials and private identifiers before sharing. Use only data you are authorized to publish.
