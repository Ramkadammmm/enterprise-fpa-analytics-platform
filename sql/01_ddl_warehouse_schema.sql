-- ===============================================================================
-- Enterprise FP&A Data Warehouse - Schema DDL Definition
-- Database Engine: Microsoft SQL Server / Azure Synapse / PostgreSQL Compatible
-- Architect: Principal Enterprise Data Architect
-- ===============================================================================

-- 1. Create Database Context
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'EDW_FPA_Enterprise')
BEGIN
    CREATE DATABASE EDW_FPA_Enterprise;
END
GO

USE EDW_FPA_Enterprise;
GO

-- 2. Drop Foreign Keys & Tables if Existing (Clean Rebuild)
IF OBJECT_ID('dbo.Fact_Financials', 'U') IS NOT NULL DROP TABLE dbo.Fact_Financials;
IF OBJECT_ID('dbo.Fact_Budget', 'U') IS NOT NULL DROP TABLE dbo.Fact_Budget;
IF OBJECT_ID('dbo.Fact_Forecast', 'U') IS NOT NULL DROP TABLE dbo.Fact_Forecast;
IF OBJECT_ID('dbo.Dim_CostCenter', 'U') IS NOT NULL DROP TABLE dbo.Dim_CostCenter;
IF OBJECT_ID('dbo.Dim_Department', 'U') IS NOT NULL DROP TABLE dbo.Dim_Department;
IF OBJECT_ID('dbo.Dim_BusinessUnit', 'U') IS NOT NULL DROP TABLE dbo.Dim_BusinessUnit;
IF OBJECT_ID('dbo.Dim_Geography', 'U') IS NOT NULL DROP TABLE dbo.Dim_Geography;
IF OBJECT_ID('dbo.Dim_Account', 'U') IS NOT NULL DROP TABLE dbo.Dim_Account;
IF OBJECT_ID('dbo.Dim_Date', 'U') IS NOT NULL DROP TABLE dbo.Dim_Date;
IF OBJECT_ID('dbo.Dim_Scenario', 'U') IS NOT NULL DROP TABLE dbo.Dim_Scenario;
GO

-- 3. Create Dimension Tables

-- Dim_Date
CREATE TABLE dbo.Dim_Date (
    DateKey INT NOT NULL PRIMARY KEY,
    FullDate DATE NOT NULL,
    Year INT NOT NULL,
    Quarter VARCHAR(2) NOT NULL,
    QuarterNum INT NOT NULL,
    MonthNum INT NOT NULL,
    MonthName VARCHAR(20) NOT NULL,
    MonthShort VARCHAR(3) NOT NULL,
    YearMonth VARCHAR(7) NOT NULL,
    WeekNum INT NOT NULL,
    DayOfWeek VARCHAR(15) NOT NULL,
    IsWeekend BIT NOT NULL,
    FiscalYear INT NOT NULL,
    FiscalQuarter VARCHAR(3) NOT NULL,
    IsPeriodClose BIT NOT NULL
);

-- Dim_Account
CREATE TABLE dbo.Dim_Account (
    AccountID INT NOT NULL PRIMARY KEY,
    AccountName VARCHAR(100) NOT NULL,
    AccountCategory VARCHAR(50) NOT NULL, -- Revenue, COGS, OpEx, Depreciation
    SubCategory VARCHAR(50) NOT NULL,
    ExpenseType VARCHAR(50) NOT NULL,
    IsExpense BIT NOT NULL,
    NormalBalance VARCHAR(6) NOT NULL CHECK (NormalBalance IN ('Debit', 'Credit')),
    DisplayOrder INT NOT NULL
);

-- Dim_Department
CREATE TABLE dbo.Dim_Department (
    DepartmentID INT NOT NULL PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL,
    DepartmentHead VARCHAR(100) NOT NULL,
    HeadRole VARCHAR(50) NOT NULL,
    TargetHeadcount INT NOT NULL
);

-- Dim_BusinessUnit
CREATE TABLE dbo.Dim_BusinessUnit (
    BusinessUnitID INT NOT NULL PRIMARY KEY,
    BusinessUnitName VARCHAR(100) NOT NULL,
    Division VARCHAR(100) NOT NULL,
    PrimaryRegion VARCHAR(50) NOT NULL
);

-- Dim_Geography
CREATE TABLE dbo.Dim_Geography (
    GeoID INT NOT NULL PRIMARY KEY,
    Country VARCHAR(50) NOT NULL,
    Region VARCHAR(50) NOT NULL,
    CurrencyCode VARCHAR(3) NOT NULL,
    ExchangeRateToUSD DECIMAL(18, 4) NOT NULL
);

-- Dim_CostCenter
CREATE TABLE dbo.Dim_CostCenter (
    CostCenterID INT NOT NULL PRIMARY KEY,
    CostCenterName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Department(DepartmentID),
    BusinessUnitID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_BusinessUnit(BusinessUnitID)
);

-- Dim_Scenario
CREATE TABLE dbo.Dim_Scenario (
    ScenarioID INT NOT NULL PRIMARY KEY,
    ScenarioName VARCHAR(50) NOT NULL,
    Description VARCHAR(255) NULL
);
GO

-- 4. Create Fact Tables

-- Fact_Financials (GL Actual Transactions)
CREATE TABLE dbo.Fact_Financials (
    TransactionID BIGINT NOT NULL PRIMARY KEY,
    DateKey INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Date(DateKey),
    AccountID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Account(AccountID),
    DepartmentID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Department(DepartmentID),
    CostCenterID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_CostCenter(CostCenterID),
    BusinessUnitID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_BusinessUnit(BusinessUnitID),
    GeoID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Geography(GeoID),
    ScenarioID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Scenario(ScenarioID),
    Amount DECIMAL(18, 2) NOT NULL,
    RevenueAmount DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    COGSAmount DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    OpExAmount DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    NetProfitImpact DECIMAL(18, 2) NOT NULL,
    IsAnomaly BIT NOT NULL DEFAULT 0,
    CreatedTimestamp DATETIME NOT NULL DEFAULT GETDATE()
);

-- Fact_Budget (Target Annual Budget Allocation)
CREATE TABLE dbo.Fact_Budget (
    BudgetKey BIGINT NOT NULL PRIMARY KEY,
    DateKey INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Date(DateKey),
    AccountID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Account(AccountID),
    DepartmentID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Department(DepartmentID),
    CostCenterID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_CostCenter(CostCenterID),
    BusinessUnitID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_BusinessUnit(BusinessUnitID),
    GeoID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Geography(GeoID),
    ScenarioID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Scenario(ScenarioID),
    BudgetAmount DECIMAL(18, 2) NOT NULL,
    CreatedTimestamp DATETIME NOT NULL DEFAULT GETDATE()
);

-- Fact_Forecast (Rolling Snapshots)
CREATE TABLE dbo.Fact_Forecast (
    ForecastKey BIGINT NOT NULL PRIMARY KEY,
    DateKey INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Date(DateKey),
    AccountID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Account(AccountID),
    DepartmentID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Department(DepartmentID),
    CostCenterID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_CostCenter(CostCenterID),
    BusinessUnitID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_BusinessUnit(BusinessUnitID),
    GeoID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Geography(GeoID),
    ScenarioID INT NOT NULL FOREIGN KEY REFERENCES dbo.Dim_Scenario(ScenarioID),
    ForecastAmount DECIMAL(18, 2) NOT NULL,
    CreatedTimestamp DATETIME NOT NULL DEFAULT GETDATE()
);
GO

PRINT 'Enterprise FP&A Schema DDL Created Successfully.';
