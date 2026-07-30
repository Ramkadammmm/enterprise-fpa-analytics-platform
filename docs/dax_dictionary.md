# Enterprise DAX Measures Dictionary

This index documents the **65 DAX Measures** built for the Enterprise FP&A Analytics Platform:

## Summary Category Breakdown

| Category | Measure Count | Primary DAX Functions Used |
|---|---|---|
| 1. Base Financial Measures | 10 | `SUM()`, `CALCULATE()`, `FILTER()` |
| 2. Time Intelligence | 12 | `TOTALYTD()`, `SAMEPERIODLASTYEAR()`, `TOTALMTD()`, `TOTALQTD()` |
| 3. Variance & Performance Analytics | 12 | `DIVIDE()`, `IF()`, `ABS()`, `FORMAT()` |
| 4. Rolling & Moving Averages | 8 | `DATESINPERIOD()`, `AVERAGEX()`, `MAX()` |
| 5. Profitability & Ratio Analytics | 10 | `DIVIDE()`, `SUMX()`, `LOOKUPVALUE()` |
| 6. Working Capital & Liquidity | 6 | Custom Ratio Expressions |
| 7. Dynamic Field Parameters & Titles | 5 | `SWITCH()`, `SELECTEDVALUE()`, `FORMAT()` |
| 8. Dynamic Row-Level Security | 2 | `USERPRINCIPALNAME()`, `LOOKUPVALUE()` |
| **TOTAL** | **65** | **Production-Grade Enterprise DAX** |

---

## Detailed Formula Reference Examples

### 1. Revenue YoY Growth %
```dax
[17. Revenue YoY Growth %] = 
DIVIDE(
    TOTALYTD([01. Actual Revenue], Dim_Date[FullDate]) - 
    CALCULATE(TOTALYTD([01. Actual Revenue], Dim_Date[FullDate]), SAMEPERIODLASTYEAR(Dim_Date[FullDate])),
    CALCULATE(TOTALYTD([01. Actual Revenue], Dim_Date[FullDate]), SAMEPERIODLASTYEAR(Dim_Date[FullDate])),
    0
)
```

### 2. Rolling 12-Month Revenue
```dax
[35. Rolling 12M Revenue] = 
CALCULATE(
    [01. Actual Revenue],
    DATESINPERIOD(Dim_Date[FullDate], MAX(Dim_Date[FullDate]), -12, MONTH)
)
```
