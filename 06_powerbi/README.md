# Sales Operations Dashboard

This Power BI Desktop project adds an interactive report over the warehouse's existing Gold views. It is saved in PBIP format so the report and semantic model remain readable in Git.

## Report contents

The Sales Overview page includes:

- Recorded sales, distinct orders, average sales per order, and Q4 share of complete years.
- Monthly sales trend.
- Sales by current product category.
- Q4's share of annual sales by complete calendar year.

The Q4 measures exclude calendar years that do not contain dated sales in all 12 months. Product categories use the current-product Gold view; they are not historical category assignments.

## Open and refresh

1. Build the warehouse and create the Gold views by following the root [README](../README.md#run-the-warehouse).
2. Open [`SalesOperations.pbip`](SalesOperations.pbip) in Power BI Desktop.
3. In the semantic model, set the `SqlServer` and `Database` parameters if your SQL Server is not `localhost` / `DataWarehouse`.
4. Configure SQL Server credentials in Power BI Desktop, then refresh the model.

The project imports `gold.fact_sales`, `gold.dim_products`, and `gold.dim_customers`. No credentials or local data cache are committed. The source data does not contain a discount field, and the product dimension keeps current records only, so the report does not claim discount impact or historical margin.
