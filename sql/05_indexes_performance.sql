-- ===============================================================================
-- Enterprise FP&A Data Warehouse - Performance Tuning & Indexing Strategy
-- Database Engine: Microsoft SQL Server / Azure Synapse Analytics
-- Author: Principal Enterprise Database Architect
-- ===============================================================================

USE EDW_FPA_Enterprise;
GO

-- 1. Create Non-Clustered Indexes for Foreign Key Joins & Slicers

-- Fact_Financials FK Indexes
CREATE NONCLUSTERED INDEX IX_Fact_Financials_DateKey ON dbo.Fact_Financials(DateKey) INCLUDE (RevenueAmount, OpExAmount, COGSAmount);
CREATE NONCLUSTERED INDEX IX_Fact_Financials_AccountID ON dbo.Fact_Financials(AccountID);
CREATE NONCLUSTERED INDEX IX_Fact_Financials_DepartmentID ON dbo.Fact_Financials(DepartmentID);
CREATE NONCLUSTERED INDEX IX_Fact_Financials_CostCenterID ON dbo.Fact_Financials(CostCenterID);
CREATE NONCLUSTERED INDEX IX_Fact_Financials_BusinessUnitID ON dbo.Fact_Financials(BusinessUnitID);
CREATE NONCLUSTERED INDEX IX_Fact_Financials_GeoID ON dbo.Fact_Financials(GeoID);

-- Fact_Budget FK Indexes
CREATE NONCLUSTERED INDEX IX_Fact_Budget_DateKey ON dbo.Fact_Budget(DateKey) INCLUDE (BudgetAmount);
CREATE NONCLUSTERED INDEX IX_Fact_Budget_Dept_Acc ON dbo.Fact_Budget(DepartmentID, AccountID);

-- Fact_Forecast FK Indexes
CREATE NONCLUSTERED INDEX IX_Fact_Forecast_DateKey ON dbo.Fact_Forecast(DateKey) INCLUDE (ForecastAmount);

-- 2. Clustered Columnstore Index (CCI) for Enterprise Scale Analytics
-- Un-comment for Azure Synapse / SQL Server Enterprise Columnstore deployment
/*
CREATE CLUSTERED COLUMNSTORE INDEX CCI_Fact_Financials ON dbo.Fact_Financials;
CREATE CLUSTERED COLUMNSTORE INDEX CCI_Fact_Budget ON dbo.Fact_Budget;
CREATE CLUSTERED COLUMNSTORE INDEX CCI_Fact_Forecast ON dbo.Fact_Forecast;
*/

-- 3. Partitioning Strategy (By Fiscal Year)
/*
CREATE PARTITION FUNCTION PF_FiscalYear (INT)
AS RANGE RIGHT FOR VALUES (20240101, 20250101, 20260101, 20270101);

CREATE PARTITION SCHEME PS_FiscalYear
AS PARTITION PF_FiscalYear ALL TO ([PRIMARY]);
*/

PRINT 'Enterprise Indexing & Performance Tuning Strategy Applied Successfully.';
