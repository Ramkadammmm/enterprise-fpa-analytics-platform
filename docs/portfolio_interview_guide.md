# Portfolio, Resume Bullet Points & Technical Interview Guide

## ATS-Optimized Resume Bullet Points

- **Architected & Deployed Enterprise FP&A Platform**: Built a multi-region Financial Planning & Analysis (FP&A) Star Schema Data Warehouse handling 36 months of GL ledger transactions ($46.98M Revenue, $33.78M OpEx) across 7 countries and 8 corporate departments.
- **Engineered 65+ Production DAX Measures**: Designed time intelligence (YTD, MTD, QTD, PY, YoY Growth %), rolling 12-month projections, EBITDA margins, working capital metrics (DSO, DPO, CCC), and dynamic field parameters in Power BI.
- **Integrated Machine Learning Anomaly Detection**: Developed Python Isolation Forest and Z-Score algorithms to audit general ledger expense transactions, successfully detecting $203.5K R&D and $188.2K marketing budget spikes.
- **Implemented Time-Series Forecasting**: Created double exponential smoothing and Holt-Winters/Prophet forecasting models achieving 93.11% forecast accuracy on rolling 12-month revenue projections.
- **Enforced Dynamic Row-Level Security (RLS)**: Built UPN-based dynamic security filtering in DAX restricting data access across CFO, Regional VP, and Department Head roles.

---

## 15+ Fortune 500 Technical Interview Q&As

### Q1: How did you design the Data Warehouse schema for the FP&A Platform?
> **Answer**: I implemented a pure Kimball Star Schema consisting of 3 fact tables (`Fact_Financials`, `Fact_Budget`, `Fact_Forecast`) and 7 dimension tables (`Dim_Date`, `Dim_Account`, `Dim_Department`, `Dim_CostCenter`, `Dim_BusinessUnit`, `Dim_Geography`, `Dim_Scenario`). All relationships are 1-to-many with single-direction filtering to prevent ambiguous filter contexts and ensure high query folding performance in SQL and Power BI.

### Q2: How did you handle Budget vs Actual variance calculations when grain levels differ?
> **Answer**: The actual GL ledger transactions occur at a daily transaction grain, while budget and forecast targets are allocated monthly. I aligned the grain by creating a monthly aggregate key (`DateKey` representing month-start `YYYYMM01`) and enforced single-direction filter propagation from `Dim_Date` and `Dim_Account` to both fact tables. In DAX, I used `CALCULATE()` with explicit filter context overrides to compare actuals against target allocations cleanly without Cartesian product explosion.

### Q3: Explain how your Python ML anomaly detection engine identifies budget breaches.
> **Answer**: The anomaly detection engine (`python/anomaly_detection.py`) utilizes a dual-tier approach: statistical Z-score screening (`|Z| > 2.5`) and scikit-learn Isolation Forest (`contamination=0.03`). Features evaluated include `OpExAmount`, `DepartmentID`, and `AccountID`. This flagged multi-sigma expense spikes such as an unexpected $203.5K cloud sandbox infrastructure charge in R&D and an unscheduled $188.2K digital campaign spike in sales.

### Q4: How do you optimize Power BI report performance when dealing with millions of rows?
> **Answer**: I apply performance tuning at 4 levels:
> 1. **Data Model**: Remove high-cardinality unused columns, use integer surrogate keys (`DateKey`).
> 2. **SQL Layer**: Apply Clustered Columnstore Indexes (CCI) and non-clustered index includes.
> 3. **Power Query (M)**: Ensure query folding is maintained up to the native database execution layer.
> 4. **DAX**: Use `DIVIDE()` instead of `/`, avoid `FILTER(AllTable, ...)` loops, and leverage Calculation Groups for repetitive measure patterns.

### Q5: How is Row-Level Security (RLS) managed dynamically?
> **Answer**: RLS is enforced using `USERPRINCIPALNAME()` mapped against `Dim_Department` and `Dim_BusinessUnit`. Department heads automatically see only their department's cost centers, Regional VPs see only their geography, and C-Suite members matching `Security_IsExecutiveUser` inherit unrestricted global visibility.
