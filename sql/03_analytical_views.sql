-- ===============================================================================
-- Enterprise FP&A Data Warehouse - Advanced Analytical Views
-- Engine: SQL Server / Azure Synapse Columnstore / PostgreSQL
-- Features: Window Functions, CTEs, P&L Summaries, Variance Analysis
-- ===============================================================================

USE EDW_FPA_Enterprise;
GO

-- 1. VIEW: Executive Income Statement (P&L Summary)
CREATE OR ALTER VIEW dbo.vw_Executive_Income_Statement AS
WITH MonthlyPnL AS (
    SELECT 
        d.Year,
        d.Quarter,
        d.YearMonth,
        d.MonthName,
        bu.BusinessUnitName,
        dept.DepartmentName,
        SUM(f.RevenueAmount) AS TotalRevenue,
        SUM(f.COGSAmount) AS TotalCOGS,
        SUM(f.RevenueAmount) - SUM(f.COGSAmount) AS GrossProfit,
        SUM(f.OpExAmount) AS TotalOpEx,
        SUM(f.NetProfitImpact) AS NetProfit
    FROM dbo.Fact_Financials f
    JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
    JOIN dbo.Dim_BusinessUnit bu ON f.BusinessUnitID = bu.BusinessUnitID
    JOIN dbo.Dim_Department dept ON f.DepartmentID = dept.DepartmentID
    GROUP BY d.Year, d.Quarter, d.YearMonth, d.MonthName, bu.BusinessUnitName, dept.DepartmentName
)
SELECT 
    Year,
    Quarter,
    YearMonth,
    MonthName,
    BusinessUnitName,
    DepartmentName,
    TotalRevenue,
    TotalCOGS,
    GrossProfit,
    CASE WHEN TotalRevenue > 0 THEN (GrossProfit / TotalRevenue) * 100 ELSE 0 END AS GrossMarginPct,
    TotalOpEx,
    NetProfit,
    CASE WHEN TotalRevenue > 0 THEN (NetProfit / TotalRevenue) * 100 ELSE 0 END AS NetMarginPct
FROM MonthlyPnL;
GO

-- 2. VIEW: Budget vs Actual Variance Analytics
CREATE OR ALTER VIEW dbo.vw_Budget_vs_Actual_Variance AS
WITH Actuals AS (
    SELECT DateKey, DepartmentID, AccountID, SUM(Amount) AS ActualAmount
    FROM dbo.Fact_Financials
    GROUP BY DateKey, DepartmentID, AccountID
),
Budgets AS (
    SELECT DateKey, DepartmentID, AccountID, SUM(BudgetAmount) AS BudgetAmount
    FROM dbo.Fact_Budget
    GROUP BY DateKey, DepartmentID, AccountID
)
SELECT 
    d.YearMonth,
    dept.DepartmentName,
    a.AccountName,
    a.AccountCategory,
    ISNULL(act.ActualAmount, 0) AS ActualAmount,
    ISNULL(bgt.BudgetAmount, 0) AS BudgetAmount,
    ISNULL(act.ActualAmount, 0) - ISNULL(bgt.BudgetAmount, 0) AS VarianceAmount,
    CASE 
        WHEN ISNULL(bgt.BudgetAmount, 0) = 0 THEN 0
        ELSE ((ISNULL(act.ActualAmount, 0) - ISNULL(bgt.BudgetAmount, 0)) / bgt.BudgetAmount) * 100
    END AS VariancePct,
    CASE 
        WHEN a.AccountCategory = 'Revenue' THEN 
            CASE WHEN ISNULL(act.ActualAmount, 0) >= ISNULL(bgt.BudgetAmount, 0) THEN 'Favorable' ELSE 'Unfavorable' END
        ELSE 
            CASE WHEN ISNULL(act.ActualAmount, 0) <= ISNULL(bgt.BudgetAmount, 0) THEN 'Favorable' ELSE 'Unfavorable' END
    END AS VarianceStatus
FROM Actuals act
FULL OUTER JOIN Budgets bgt ON act.DateKey = bgt.DateKey AND act.DepartmentID = bgt.DepartmentID AND act.AccountID = bgt.AccountID
JOIN dbo.Dim_Date d ON COALESCE(act.DateKey, bgt.DateKey) = d.DateKey
JOIN dbo.Dim_Department dept ON COALESCE(act.DepartmentID, bgt.DepartmentID) = dept.DepartmentID
JOIN dbo.Dim_Account a ON COALESCE(act.AccountID, bgt.AccountID) = a.AccountID;
GO

-- 3. VIEW: Rolling 12-Month Revenue & OpEx (Window Functions)
CREATE OR ALTER VIEW dbo.vw_Rolling_12Month_Financials AS
WITH MonthlyAgg AS (
    SELECT 
        d.YearMonth,
        MIN(d.FullDate) AS MonthStartDate,
        SUM(f.RevenueAmount) AS MonthlyRevenue,
        SUM(f.OpExAmount) AS MonthlyOpEx
    FROM dbo.Fact_Financials f
    JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
    GROUP BY d.YearMonth
)
SELECT 
    YearMonth,
    MonthStartDate,
    MonthlyRevenue,
    SUM(MonthlyRevenue) OVER (
        ORDER BY MonthStartDate 
        ROWS BETWEEN 11 PRECEDING AND CURRENT ROW
    ) AS Rolling12M_Revenue,
    MonthlyOpEx,
    SUM(MonthlyOpEx) OVER (
        ORDER BY MonthStartDate 
        ROWS BETWEEN 11 PRECEDING AND CURRENT ROW
    ) AS Rolling12M_OpEx,
    AVG(MonthlyRevenue) OVER (
        ORDER BY MonthStartDate 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS Moving3M_Avg_Revenue
FROM MonthlyAgg;
GO

PRINT 'Enterprise FP&A Analytical Views Created Successfully.';
