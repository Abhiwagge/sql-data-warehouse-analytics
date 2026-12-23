/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    Creates the DataWarehouse database only when it does not exist, then
    creates the bronze, silver, and gold schemas if they are missing.
    Existing databases and their data are left intact.
*/

USE master;
GO

IF DB_ID(N'DataWarehouse') IS NULL
   CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'bronze')
   EXEC(N'CREATE SCHEMA bronze');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'silver')
   EXEC(N'CREATE SCHEMA silver');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'gold')
   EXEC(N'CREATE SCHEMA gold');
GO
