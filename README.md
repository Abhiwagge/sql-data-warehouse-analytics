# SQL Data Warehouse & Sales Analytics

[![SQL Server 2022](https://img.shields.io/badge/SQL_Server-2022-CC2927?logo=microsoftsqlserver&logoColor=white)](https://learn.microsoft.com/sql/sql-server/)
[![MIT License](https://img.shields.io/github/license/Abhiwagge/sql-data-warehouse-analytics)](LICENSE)

> A SQL Server warehouse and analytics portfolio project by [Abhiwagge](https://github.com/Abhiwagge), built on the instructional foundation by [DataWithBaraa](https://github.com/DataWithBaraa/sql-data-warehouse-project).

The upstream project provides the CRM/ERP sample data, Medallion Architecture, core ETL scripts, and supporting documentation. This repository preserves that foundation and its MIT license, and adds a safer database bootstrap, a cross-platform CSV path correction, and an original SQL analytics pack.

Clone this portfolio repository with:

```bash
git clone https://github.com/Abhiwagge/sql-data-warehouse-analytics.git
```

## Project overview

Six CSV extracts from CRM and ERP are loaded into SQL Server. The warehouse processes them through Bronze, Silver, and Gold layers. The Gold views expose a customer dimension, current-product dimension, and sales fact for downstream analysis.

The Gold objects are views, not persisted fact/dimension tables. Product history is intentionally excluded from `gold.dim_products`; the source requirements focus on the latest dataset rather than historization.

## At a glance

| Area | Project details |
|---|---|
| Problem | Integrate CRM customer, product, and sales data with ERP demographics, locations, and product categories. |
| Stack | SQL Server 2022, T-SQL, CSV, Docker Compose for the included Mac setup. |
| Modeling | Bronze and Silver tables feed Gold customer/product dimensions and a sales fact view. |
| Analytics | Monthly sales trends, category/product performance, customer RFM, and country performance. |
| Engineering focus | Repeatable database setup, data-quality checks, case-correct file loading, and local-only SQL Server exposure. |

### Source snapshot

Counts are rows in the checked-in CSV files, excluding headers; they describe the input snapshot, not a claim that the pipeline has been run.

| Source file | Rows |
|---|---:|
| `source_crm/cust_info.csv` | 18,494 |
| `source_crm/prd_info.csv` | 397 |
| `source_crm/sales_details.csv` | 60,398 |
| `source_erp/CUST_AZ12.csv` | 18,484 |
| `source_erp/LOC_A101.csv` | 18,484 |
| `source_erp/PX_CAT_G1V2.csv` | 37 |

The sales file contains 27,659 distinct order IDs; its source order-date values span 2010-12-29 through 2014-01-28.

## My contribution

- Made database/schema initialization repeatable without dropping an existing warehouse.
- Corrected ERP filename casing so bulk loads match the checked-in files on case-sensitive systems.
- Added four Gold-layer analysis queries: monthly trends, product performance, customer RFM, and country performance.
- Removed the committed SA password, made the Mac launcher prompt at runtime, and bound the SQL Server port to localhost.

## Visual overview

These architecture and lineage diagrams are included in the upstream project materials and are shown here as project visuals.

### Medallion architecture

[![High-level architecture: CRM and ERP sources flow through Bronze, Silver, and Gold](02_docs/data_architecture.png)](02_docs/data_architecture.png)

### Data lineage from source files to Gold views

[![Data flow from CRM and ERP source tables through Bronze and Silver into Gold](02_docs/data_flow.png)](02_docs/data_flow.png)

### CRM and ERP source integration

[![CRM and ERP source table relationships used to integrate customer, product, and sales data](02_docs/data_integration.png)](02_docs/data_integration.png)

## Repository map

```text
00_setup/       Platform setup guide and Mac Docker launcher
01_datasets/    Three CRM and three ERP CSV source files
02_docs/        Requirements, data catalog, naming conventions, diagrams
03_scripts/     Database bootstrap and Bronze/Silver/Gold DDL and load logic
04_tests/       Silver and Gold data-quality checks
05_analytics/   Original SQL Server analysis queries
```

For field definitions and the final Gold model, see the [Gold data catalog](02_docs/data_catalog.md) and [data model diagram](02_docs/data_model.png).

## Prerequisites

- SQL Server 2022
- A SQL client capable of running SQL Server scripts, such as SSMS or Azure Data Studio
- Docker Desktop for the included Mac container setup

For platform-specific installation steps, consult [`00_setup/SETUP GUIDE - read me first.pdf`](00_setup/SETUP%20GUIDE%20-%20read%20me%20first.pdf).

## Run the warehouse

### 1. Start SQL Server and make the CSVs available

The Bronze loader uses the path `C:\sql\dwh_project\01_datasets\`. On Windows, place `01_datasets` there or update the six paths in [`03_scripts/bronze/proc_load_bronze.sql`](03_scripts/bronze/proc_load_bronze.sql).

On Mac, start Docker Desktop and run [`00_setup/mac-docker/start.command`](00_setup/mac-docker/start.command). The script prompts for an SA password, starts the SQL Server container bound to `127.0.0.1:1433`, and copies `01_datasets` into the container path used by the loader. The password is not stored in the repository or printed by the launcher.

For manual Compose use, set `MSSQL_SA_PASSWORD` in the environment before running Compose; there is no default password.

### 2. Create the database and schemas

Run [`03_scripts/init_database.sql`](03_scripts/init_database.sql). It creates `DataWarehouse` only if it does not already exist, then creates the `bronze`, `silver`, and `gold` schemas if missing. It does not drop an existing database or its data.

### 3. Create and load each layer

Run each layer's DDL before its load procedure:

1. `03_scripts/bronze/ddl_bronze.sql`
2. `03_scripts/bronze/proc_load_bronze.sql`, then execute `EXEC bronze.load_bronze;`
3. `03_scripts/silver/ddl_silver.sql`
4. `03_scripts/silver/proc_load_silver.sql`, then execute `EXEC silver.load_silver;`
5. `03_scripts/gold/ddl_gold.sql`

The Bronze and Silver load procedures truncate their target tables before reloading. The layer DDL scripts drop and recreate their layer tables or views; rerunning them is destructive to those objects and their data. Review the scripts before rerunning against a database you need to preserve.

### 4. Check and analyze the data

Run `04_tests/quality_checks_silver.sql` after the Silver load and `04_tests/quality_checks_gold.sql` after the Gold views are created. Then run the queries in `05_analytics` against the Gold views.

## Analytics pack

All queries use the columns defined by the existing Gold views; each file can be run independently after the warehouse build.

| Query | Analysis |
|---|---|
| [`monthly_sales_trends.sql`](05_analytics/monthly_sales_trends.sql) | Monthly order and unit counts, sales, change from the prior month with activity, and cumulative sales. Months with no sales are not generated. |
| [`product_performance.sql`](05_analytics/product_performance.sql) | Category/subcategory totals and top five product sales ranks per category, including ties. Products reflect the current Gold dimension only. |
| [`customer_rfm.sql`](05_analytics/customer_rfm.sql) | Customer recency, distinct-order frequency, and sales-based monetary value with relative quartile scores. Recency uses the latest order date in the loaded facts. |
| [`country_performance.sql`](05_analytics/country_performance.sql) | Orders, customers, units, sales, and average sales per distinct order by country, retaining unmatched facts as unknown. |

RFM scores are relative to the customer population in the loaded data: a score of `4` is favorable for each metric, and quartile boundaries can split customers with tied values. The RFM frequency and monetary measures include all dated and undated fact rows for customers who also have at least one dated order.

These are analytical queries, not claims about measured business results. The sample data supports exploration of customer behavior, product performance, and sales trends; validate source quality and definitions before using the outputs for decisions.

## Outcome

The project produces a reusable SQL Server warehouse model and a set of runnable analyses that answer common sales questions from the included sample data. It does not include a BI dashboard or assert business findings; the SQL outputs are the handoff for further analysis.

## Project work and attribution

The upstream repository by [DataWithBaraa](https://github.com/DataWithBaraa/sql-data-warehouse-project) is the source of the warehouse foundation and sample materials. This snapshot starts from upstream commit `aabd4928845a6a7c6f96de2e4b0832d6d2e07ab7`. The original course materials and attribution remain available in the repository; the inherited [`LICENSE`](LICENSE) is MIT.

## Scope and trade-offs

The Bronze and Silver procedures perform full reloads, the Gold layer is implemented as views, and the source requirements do not include historical product snapshots. The included Gold data-quality checks should be executed after loading the layers; no measured analytics findings are asserted here.

## License

See [`LICENSE`](LICENSE) for the MIT license and its original copyright notice.
