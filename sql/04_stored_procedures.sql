-- ===============================================================================
-- Enterprise FP&A Data Warehouse - Stored Procedures
-- Engine: SQL Server / Azure Synapse
-- Author: Principal Enterprise Data Architect
-- ===============================================================================

USE EDW_FPA_Enterprise;
GO

-- 1. PROCEDURE: Month-End Financial Closing & Reconciliation Procedure
CREATE OR ALTER PROCEDURE dbo.sp_Perform_MonthEnd_Close
    @TargetYearMonth VARCHAR(7),
    @ExecutedBy VARCHAR(100) = 'Automated_FP&A_Pipeline'
AS
BEGIN
    SET NOCOUNT ON;

    PRINT '==================================================';
    PRINT 'STARTING MONTH-END CLOSE FOR: ' + @TargetYearMonth;
    PRINT '==================================================';

    -- Step 1: Check for any orphaned records
    DECLARE @OrphanCount INT;
    SELECT @OrphanCount = COUNT(*)
    FROM dbo.Fact_Financials f
    LEFT JOIN dbo.Dim_Account a ON f.AccountID = a.AccountID
    JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
    WHERE d.YearMonth = @TargetYearMonth AND a.AccountID IS NULL;

    IF @OrphanCount > 0
    BEGIN
        RAISERROR('ERROR: Found %d orphaned transaction records. Closing aborted.', 16, 1, @OrphanCount);
        RETURN;
    END

    -- Step 2: Update Month-End Status Flag in Dim_Date
    UPDATE dbo.Dim_Date
    SET IsPeriodClose = 1
    WHERE YearMonth = @TargetYearMonth;

    -- Step 3: Compute Summary Audit Log
    DECLARE @TotalRev DECIMAL(18,2), @TotalOpEx DECIMAL(18,2), @TxCount INT;
    
    SELECT 
        @TotalRev = SUM(f.RevenueAmount),
        @TotalOpEx = SUM(f.OpExAmount),
        @TxCount = COUNT(*)
    FROM dbo.Fact_Financials f
    JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
    WHERE d.YearMonth = @TargetYearMonth;

    PRINT 'MONTH-END RECONCILIATION SUCCESSFUL:';
    PRINT '  Period:               ' + @TargetYearMonth;
    PRINT '  Total Transactions:   ' + CAST(@TxCount AS VARCHAR(20));
    PRINT '  Total Closed Revenue: $' + CAST(@TotalRev AS VARCHAR(30));
    PRINT '  Total Closed OpEx:    $' + CAST(@TotalOpEx AS VARCHAR(30));
    PRINT '==================================================';
END;
GO

-- 2. PROCEDURE: Dynamic Department Profitability & Variance Report
CREATE OR ALTER PROCEDURE dbo.sp_Get_Department_Variance_Report
    @StartYearMonth VARCHAR(7),
    @EndYearMonth VARCHAR(7),
    @DepartmentID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        d.YearMonth,
        dept.DepartmentName,
        SUM(f.RevenueAmount) AS ActualRevenue,
        SUM(b.BudgetAmount) AS BudgetAmount,
        SUM(f.RevenueAmount) - SUM(b.BudgetAmount) AS VarianceUSD,
        CASE 
            WHEN SUM(b.BudgetAmount) > 0 THEN ((SUM(f.RevenueAmount) - SUM(b.BudgetAmount)) / SUM(b.BudgetAmount)) * 100
            ELSE 0
        END AS VariancePct
    FROM dbo.Fact_Financials f
    JOIN dbo.Fact_Budget b ON f.DateKey = b.DateKey AND f.AccountID = b.AccountID AND f.DepartmentID = b.DepartmentID
    JOIN dbo.Dim_Date d ON f.DateKey = d.DateKey
    JOIN dbo.Dim_Department dept ON f.DepartmentID = dept.DepartmentID
    WHERE d.YearMonth BETWEEN @StartYearMonth AND @EndYearMonth
      AND (@DepartmentID IS NULL OR f.DepartmentID = @DepartmentID)
    GROUP BY d.YearMonth, dept.DepartmentName
    ORDER BY d.YearMonth, dept.DepartmentName;
END;
GO

PRINT 'Enterprise FP&A Stored Procedures Created Successfully.';
