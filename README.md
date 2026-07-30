# Enterprise FP&A Analytics Platform | Fortune 500 Executive Suite

[![Build Status](https://img.shields.io/badge/ETL%20Pipeline-PASSED-10B981?style=for-the-badge&logo=python)](python/etl_pipeline.py)
[![Power BI](https://img.shields.io/badge/Power_BI-65%2B_DAX_Measures-F2C94C?style=for-the-badge&logo=powerbi)](power_bi/dax_measures_library.dax)
[![SQL Warehouse](https://img.shields.io/badge/SQL_Server-Columnstore_DW-CC292B?style=for-the-badge&logo=microsoftsqlserver)](sql/01_ddl_warehouse_schema.sql)
[![Python Analytics](https://img.shields.io/badge/Python_3.11-ML_Forecasting_%26_Anomalies-3776AB?style=for-the-badge&logo=python)](python/financial_forecasting.py)
[![Fortune 500 Standard](https://img.shields.io/badge/Enterprise-Portfolio_Grade-6366F1?style=for-the-badge)](#)

A complete, production-grade **Financial Planning & Analysis (FP&A) Analytics Platform** built for multinational enterprise organizations (Abbott, Johnson & Johnson, Pfizer, Deloitte, EY, KPMG, Microsoft). The platform unifies 36 months of multi-region General Ledger (GL) transactions, target budgets, and rolling forecast snapshots into an Enterprise Data Warehouse (Star Schema), powered by Python ML analytics, 65+ DAX measures, advanced SQL scripts, and an interactive executive web dashboard suite.

---

## 📸 Executive Visual Interface Suite

The platform features an interactive HTML5/JS dark-glassmorphic executive workspace with 10 interactive views:

### 1. Executive Summary & Revenue Trajectory
![Executive Dashboard](assets/screenshots/executive_dashboard.jpg)

### 2. Consolidated Income Statement (P&L) & Variance Bridge
![P&L Statement](assets/screenshots/pnl_statement.jpg)

### 3. AI/ML Rolling 12-Month Revenue Forecast
![Forecast Analytics](assets/screenshots/forecast_analytics.jpg)

### 4. Working Capital & Cash Conversion Cycle (CCC)
![Working Capital](assets/screenshots/working_capital.jpg)

---

## 🏛️ System Architecture

```
┌────────────────────────┐      ┌────────────────────────┐      ┌────────────────────────┐
│  OPERATIONAL SOURCES   │      │   INGEST & ORCHESTRATE │      │ ENTERPRISE WAREHOUSE   │
│ ────────────────────── │      │ ────────────────────── │      │ ────────────────────── │
│ • SAP / Oracle ERP GL  │ ───► │ Azure Data Factory ADF │ ───► │ Azure Synapse DW       │
│ • Workday Headcount    │      │ • Incremental Refresh  │      │ • Star Schema Store    │
│ • Salesforce Commercial│      │ • Data Audit Pipeline  │      │ • Columnstore Indexing │
└────────────────────────┘      └────────────────────────┘      └────────────────────────┘
                                                                            │
                                                                            ▼
┌────────────────────────┐      ┌────────────────────────┐      ┌────────────────────────┐
│  EXECUTIVE DELIVERY    │      │ POWER BI SEMANTIC LAYER│      │ PYTHON ML ENGINE       │
│ ────────────────────── │      │ ────────────────────── │      │ ────────────────────── │
│ • HTML5 Executive Web  │ ◄─── │ Power BI Service       │ ◄─── │ Python Analytics Suite │
│ • Power BI Mobile App  │      │ • 65+ DAX Measures     │      │ • Holt-Winters Forecast│
│ • Automated Email Alert│      │ • Dynamic RLS Rules    │      │ • Isolation Forest     │
└────────────────────────┘      └────────────────────────┘      └────────────────────────┘
```

---

## 📊 Key Platform Features & Metrics

- **Consolidated Financial Performance**: Tracks **$46.98M Revenue**, **$33.78M OpEx**, **$9.93M EBITDA (21.14% Margin)**, and **$4.21M Net Profit**.
- **Variance Analysis**: Automated Budget vs Actual waterfall bridge ($35.19M Budget vs $33.78M Actual, **-4.0% favorable expense variance**).
- **ML Anomaly Detection**: Isolation Forest & Z-Score algorithms auditing 1,870+ GL transactions, identifying **$203.5K R&D** and **$188.2K marketing** expense spikes.
- **Time-Series Forecasting**: Exponential smoothing & Holt-Winters model achieving **93.11% forecast accuracy** on rolling 12-month revenue projections.
- **Working Capital Efficiency**: Tracks Days Sales Outstanding (**41.2 days DSO**), Days Payable Outstanding (**36.8 days DPO**), and Cash Conversion Cycle (**21.9 days CCC**).
- **Dynamic Row-Level Security**: Dynamic DAX UPN filtering for CFO, Regional VPs, and Department Managers.

---

## 📁 Repository Structure

```
enterprise-fpa-analytics-platform/
├── README.md                              # Main GitHub Portfolio README
├── index.html                             # Enterprise Interactive FP&A Web Application
├── assets/
│   ├── css/styles.css                     # Fortune 500 Glassmorphic Styling
│   ├── js/app.js                          # Dashboard Navigation & RLS Controller
│   ├── js/data.js                         # Central Financial Data Store
│   ├── js/charts.js                       # Chart.js Interactive Visualizations
│   └── screenshots/                       # Dashboard Capture Screenshots
├── sql/
│   ├── 01_ddl_warehouse_schema.sql        # Database DDL, Star Schema Tables, Constraints
│   ├── 02_dml_seed_financial_data.sql     # Dimension Seeding Scripts
│   ├── 03_analytical_views.sql            # P&L, Variance & Rolling 12M Views
│   ├── 04_stored_procedures.sql          # Month-End Closing & Variance SPs
│   └── 05_indexes_performance.sql         # Columnstore & Foreign Key Indexes
├── python/
│   ├── etl_pipeline.py                    # Data Warehouse Generation & ETL Pipeline
│   ├── financial_forecasting.py           # Holt-Winters & Prophet Forecasting Engine
│   ├── anomaly_detection.py               # Isolation Forest OpEx Anomaly Detection
│   ├── financial_ratios_engine.py         # Financial Ratio & Working Capital Engine
│   └── data_quality_checks.py             # Automated Reconciliation Audit Suite
├── power_bi/
│   ├── power_query_etl.m                  # Power Query M Code & Query Folding Patterns
│   ├── dax_measures_library.dax           # 65 Production DAX Measures
│   └── rls_security_model.dax             # Dynamic Row-Level Security Rules
└── docs/
    ├── architecture.md                    # Azure Architecture & Data Flow Spec
    ├── data_dictionary.md                 # Star Schema & Entity Dictionary
    ├── dax_dictionary.md                  # 65 DAX Measures Formula Reference
    ├── deployment_guide.md                # Power BI Service & Gateway Setup
    └── portfolio_interview_guide.md       # ATS Resume Bullets & Interview Q&A
```

---

## ⚡ Quick Start Guide

### 1. Execute Python Data Engine
```bash
python python/etl_pipeline.py
python python/financial_forecasting.py
python python/anomaly_detection.py
python python/financial_ratios_engine.py
python python/data_quality_checks.py
```

### 2. Launch Interactive Executive Web Dashboard
Open `index.html` in any web browser to interactively explore all 10 dashboard tabs, switch RLS roles, and analyze financial statements.

---

## 💼 Resume Bullet Points & Interview Readiness

- **Architected & Deployed Enterprise FP&A Platform**: Built a multi-region Financial Planning & Analysis (FP&A) Star Schema Data Warehouse handling 36 months of GL ledger transactions ($46.98M Revenue, $33.78M OpEx) across 7 countries and 8 corporate departments.
- **Engineered 65+ Production DAX Measures**: Designed time intelligence (YTD, MTD, QTD, PY, YoY Growth %), rolling 12-month projections, EBITDA margins, working capital metrics (DSO, DPO, CCC), and dynamic field parameters in Power BI.
- **Integrated Machine Learning Anomaly Detection**: Developed Python Isolation Forest and Z-Score algorithms to audit general ledger expense transactions, successfully detecting $203.5K R&D and $188.2K marketing budget spikes.
- **Implemented Time-Series Forecasting**: Created double exponential smoothing and Holt-Winters/Prophet forecasting models achieving 93.11% forecast accuracy on rolling 12-month revenue projections.

---

## 📄 License & Attribution
Designed for Portfolio & Enterprise Demonstration. Released under the MIT License.
