# Enterprise Data Warehouse - Data Dictionary & Star Schema Specification

## Star Schema Design

The Data Warehouse follows Kimball Star Schema modeling guidelines:

- **3 Fact Tables**: `Fact_Financials` (GL Ledger Actuals), `Fact_Budget` (Target Allocations), `Fact_Forecast` (Rolling Snapshots).
- **7 Dimension Tables**: `Dim_Date`, `Dim_Account`, `Dim_Department`, `Dim_CostCenter`, `Dim_BusinessUnit`, `Dim_Geography`, `Dim_Scenario`.

---

## 1. Fact_Financials (GL Ledger Transactions)

| Column Name | Data Type | Key Type | Nullable | Description |
|---|---|---|---|---|
| `TransactionID` | BIGINT | Primary Key | No | Unique transaction identifier |
| `DateKey` | INT | Foreign Key | No | Links to `Dim_Date(DateKey)` |
| `AccountID` | INT | Foreign Key | No | Links to `Dim_Account(AccountID)` |
| `DepartmentID` | INT | Foreign Key | No | Links to `Dim_Department(DepartmentID)` |
| `CostCenterID` | INT | Foreign Key | No | Links to `Dim_CostCenter(CostCenterID)` |
| `BusinessUnitID` | INT | Foreign Key | No | Links to `Dim_BusinessUnit(BusinessUnitID)` |
| `GeoID` | INT | Foreign Key | No | Links to `Dim_Geography(GeoID)` |
| `ScenarioID` | INT | Foreign Key | No | Links to `Dim_Scenario(ScenarioID)` |
| `Amount` | DECIMAL(18,2) | Measure | No | Transaction financial amount ($) |
| `RevenueAmount` | DECIMAL(18,2) | Measure | No | Revenue portion ($) |
| `COGSAmount` | DECIMAL(18,2) | Measure | No | Cost of Goods Sold portion ($) |
| `OpExAmount` | DECIMAL(18,2) | Measure | No | Operating Expense portion ($) |
| `NetProfitImpact` | DECIMAL(18,2) | Measure | No | Net profit contribution ($) |
| `IsAnomaly` | BIT | Flag | No | Flagged by Isolation Forest (1=Yes) |

---

## 2. Dim_Account (Chart of Accounts)

| Column Name | Data Type | Key Type | Nullable | Description |
|---|---|---|---|---|
| `AccountID` | INT | Primary Key | No | Account code (e.g. 1001, 3001) |
| `AccountName` | VARCHAR(100) | Attribute | No | Descriptive account title |
| `AccountCategory` | VARCHAR(50) | Attribute | No | Revenue, COGS, OpEx, Depreciation |
| `SubCategory` | VARCHAR(50) | Attribute | No | Financial Statement sub-group |
| `ExpenseType` | VARCHAR(50) | Attribute | No | Personnel, Technology, Marketing |
| `IsExpense` | BIT | Flag | No | Expense indicator (1=Yes, 0=No) |
| `NormalBalance` | VARCHAR(6) | Attribute | No | Debit or Credit |
| `DisplayOrder` | INT | Attribute | No | Sort order for P&L presentation |
