"""
Enterprise FP&A Analytics Platform - ETL & Data Warehouse Generator Pipeline
Author: Enterprise Data & Analytics Engineering
Description: Complete Python ETL pipeline to generate, clean, validate, and extract 
             realistic Fortune 500 multi-region Financial Planning & Analysis (FP&A) data.
"""

import os
import sys
import numpy as np
import pandas as pd
from datetime import datetime, timedelta

DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "data")
os.makedirs(DATA_DIR, exist_ok=True)

def generate_star_schema():
    print("=" * 60)
    print("STARTING ENTERPRISE FP&A DATAWAREHOUSE ETL PIPELINE")
    print("=" * 60)

    # 1. DIM_DATE (Calendar & Fiscal)
    print("[1/10] Building Dim_Date (36 Months: 2024-01-01 to 2026-12-31)...")
    date_range = pd.date_range(start="2024-01-01", end="2026-12-31", freq="D")
    dim_date = pd.DataFrame({
        "DateKey": date_range.strftime("%Y%m%d").astype(int),
        "FullDate": date_range,
        "Year": date_range.year,
        "Quarter": "Q" + date_range.quarter.astype(str),
        "QuarterNum": date_range.quarter,
        "MonthNum": date_range.month,
        "MonthName": date_range.strftime("%B"),
        "MonthShort": date_range.strftime("%b"),
        "YearMonth": date_range.strftime("%Y-%m"),
        "WeekNum": date_range.isocalendar().week,
        "DayOfWeek": date_range.strftime("%A"),
        "IsWeekend": date_range.dayofweek.isin([5, 6]).astype(int),
        "FiscalYear": date_range.year,
        "FiscalQuarter": "FQ" + date_range.quarter.astype(str),
        "IsPeriodClose": (date_range.is_month_end).astype(int)
    })

    # 2. DIM_ACCOUNT (Chart of Accounts)
    print("[2/10] Building Dim_Account (Financial Statement Hierarchy)...")
    accounts = [
        # Revenue
        (1001, "Enterprise License Revenue", "Revenue", "Product Revenue", "Operating Revenue", 0, "Credit", 1),
        (1002, "SaaS Subscription Revenue", "Revenue", "Product Revenue", "Operating Revenue", 0, "Credit", 2),
        (1003, "Professional Services Revenue", "Revenue", "Services Revenue", "Operating Revenue", 0, "Credit", 3),
        (1004, "Maintenance & Support Revenue", "Revenue", "Services Revenue", "Operating Revenue", 0, "Credit", 4),
        
        # COGS
        (2001, "Cloud Hosting & Infrastructure", "COGS", "Cost of Revenue", "Direct Expense", 1, "Debit", 5),
        (2002, "Customer Success & Delivery", "COGS", "Cost of Revenue", "Direct Expense", 1, "Debit", 6),
        (2003, "Third-Party Software Licensing", "COGS", "Cost of Revenue", "Direct Expense", 1, "Debit", 7),
        
        # OpEx - Sales & Marketing
        (3001, "Sales Salaries & Commissions", "Operating Expense", "Sales & Marketing", "Personnel", 1, "Debit", 8),
        (3002, "Digital Advertising & Campaigns", "Operating Expense", "Sales & Marketing", "Marketing & Growth", 1, "Debit", 9),
        (3003, "Events & Conferences", "Operating Expense", "Sales & Marketing", "Marketing & Growth", 1, "Debit", 10),
        
        # OpEx - Research & Development
        (4001, "Engineering & Product Salaries", "Operating Expense", "Research & Development", "Personnel", 1, "Debit", 11),
        (4002, "Cloud R&D Sandbox Infrastructure", "Operating Expense", "Research & Development", "Technology", 1, "Debit", 12),
        (4003, "IP & Patent Legal Expense", "Operating Expense", "Research & Development", "Professional Fees", 1, "Debit", 13),
        
        # OpEx - General & Administrative
        (5001, "Executive & G&A Salaries", "Operating Expense", "General & Admin", "Personnel", 1, "Debit", 14),
        (5002, "Office Facilities & Leases", "Operating Expense", "General & Admin", "Facilities", 1, "Debit", 15),
        (5003, "IT Infrastructure & Security", "Operating Expense", "General & Admin", "Technology", 1, "Debit", 16),
        (5004, "Legal, Audit & Consulting", "Operating Expense", "General & Admin", "Professional Fees", 1, "Debit", 17),
        (5005, "Travel & Entertainment", "Operating Expense", "General & Admin", "Travel", 1, "Debit", 18),
        
        # Depreciation & Amortization
        (6001, "Depreciation - Hardware & Equipment", "Depreciation & Amort", "Non-Operating Expense", "Depreciation", 1, "Debit", 19),
        (6002, "Amortization - Intangible Assets", "Depreciation & Amort", "Non-Operating Expense", "Amortization", 1, "Debit", 20)
    ]
    dim_account = pd.DataFrame(accounts, columns=[
        "AccountID", "AccountName", "AccountCategory", "SubCategory", "ExpenseType", "IsExpense", "NormalBalance", "DisplayOrder"
    ])

    # 3. DIM_DEPARTMENT
    print("[3/10] Building Dim_Department...")
    departments = [
        (10, "Sales & Commercial", "Sarah Jenkins", "VP Commercial", 180),
        (20, "Marketing & Brand", "Michael Chang", "VP Marketing", 65),
        (30, "Research & Development", "Dr. Aris Thorne", "CTO & SVP R&D", 320),
        (40, "Customer Success", "Elena Rostova", "VP Customer Operations", 140),
        (50, "Information Technology", "David Miller", "CIO", 85),
        (60, "Finance & FP&A", "Marcus Vance", "CFO", 45),
        (70, "Human Resources", "Rachel Adams", "CHRO", 35),
        (80, "Legal & Compliance", "Jonathan Sterling", "General Counsel", 25)
    ]
    dim_department = pd.DataFrame(departments, columns=["DepartmentID", "DepartmentName", "DepartmentHead", "HeadRole", "TargetHeadcount"])

    # 4. DIM_BUSINESSUNIT
    print("[4/10] Building Dim_BusinessUnit...")
    business_units = [
        (1, "Americas Enterprise", "Enterprise SaaS & Hardware", "North America"),
        (2, "EMEA Commercial", "Commercial & Mid-Market", "Europe & MEA"),
        (3, "APAC Growth", "Emerging Markets & APAC", "Asia-Pacific"),
        (4, "Global Healthcare & Pharma", "Specialized Enterprise Solutions", "Worldwide")
    ]
    dim_businessunit = pd.DataFrame(business_units, columns=["BusinessUnitID", "BusinessUnitName", "Division", "PrimaryRegion"])

    # 5. DIM_GEOGRAPHY
    print("[5/10] Building Dim_Geography...")
    geography = [
        (101, "United States", "North America", "USD", 1.00),
        (102, "United Kingdom", "EMEA", "GBP", 1.28),
        (103, "Germany", "EMEA", "EUR", 1.09),
        (104, "Switzerland", "EMEA", "CHF", 1.12),
        (105, "Singapore", "APAC", "SGD", 0.74),
        (106, "Japan", "APAC", "JPY", 0.0067),
        (107, "Australia", "APAC", "AUD", 0.66)
    ]
    dim_geography = pd.DataFrame(geography, columns=["GeoID", "Country", "Region", "CurrencyCode", "ExchangeRateToUSD"])

    # 6. DIM_COSTCENTER
    print("[6/10] Building Dim_CostCenter...")
    cost_centers = [
        (101, "CC-Americas Sales", 10, 1),
        (102, "CC-EMEA Sales", 10, 2),
        (103, "CC-APAC Sales", 10, 3),
        (201, "CC-Global Demand Gen", 20, 1),
        (301, "CC-Platform Engineering", 30, 1),
        (302, "CC-AI & ML Labs", 30, 1),
        (401, "CC-Global Support", 40, 1),
        (501, "CC-Enterprise IT", 50, 1),
        (601, "CC-Corporate FP&A", 60, 1),
        (701, "CC-Talent Acquisition", 70, 1),
        (801, "CC-Legal Governance", 80, 1)
    ]
    dim_costcenter = pd.DataFrame(cost_centers, columns=["CostCenterID", "CostCenterName", "DepartmentID", "BusinessUnitID"])

    # 7. DIM_SCENARIO
    print("[7/10] Building Dim_Scenario...")
    scenarios = [
        (1, "Actual", "Historical ledger actual financial results"),
        (2, "Budget", "Approved Annual Board Budget"),
        (3, "Forecast", "Current Q3 Rolling 12M Forecast"),
        (4, "Prior Year Actual", "Prior year historical results for variance analysis")
    ]
    dim_scenario = pd.DataFrame(scenarios, columns=["ScenarioID", "ScenarioName", "Description"])

    # 8. GENERATING FACT_FINANCIALS (Actuals)
    print("[8/10] Generating Fact_Financials (GL Transactions 2024-2026)...")
    np.random.seed(42)
    
    monthly_dates = pd.date_range(start="2024-01-01", end="2026-12-31", freq="MS")
    records = []
    trans_id = 100000

    for m_date in monthly_dates:
        date_key = int(m_date.strftime("%Y%m01"))
        year = m_date.year
        month = m_date.month
        
        # Seasonality factors: Q4 boost, Q1 baseline
        seasonality = 1.0 + (0.20 if month in [11, 12] else (0.10 if month in [9, 10] else -0.05))
        growth_factor = 1.0 + (0.15 * (year - 2024)) # 15% YoY enterprise growth
        
        for cc_row in dim_costcenter.itertuples():
            cc_id = cc_row.CostCenterID
            dept_id = cc_row.DepartmentID
            bu_id = cc_row.BusinessUnitID
            geo_id = np.random.choice(dim_geography["GeoID"])
            
            # Select relevant accounts based on department
            if dept_id == 10: # Sales
                account_ids = [1001, 1002, 1003, 1004, 3001, 3002, 3003, 5005]
            elif dept_id == 20: # Marketing
                account_ids = [3002, 3003, 5005]
            elif dept_id == 30: # R&D
                account_ids = [2001, 4001, 4002, 4003, 6001]
            elif dept_id == 40: # Customer Success
                account_ids = [2002, 2003, 5005]
            else: # Finance, IT, HR, Legal
                account_ids = [5001, 5002, 5003, 5004, 5005, 6001, 6002]

            for acc_id in account_ids:
                acc_info = dim_account[dim_account["AccountID"] == acc_id].iloc[0]
                category = acc_info["AccountCategory"]
                
                # Base amounts by category
                if category == "Revenue":
                    base_val = np.random.uniform(120000, 450000) * growth_factor * seasonality
                    actual_val = round(base_val, 2)
                    cogs_val = 0.0
                    opex_val = 0.0
                elif category == "COGS":
                    base_val = np.random.uniform(25000, 90000) * growth_factor
                    actual_val = round(base_val, 2)
                    cogs_val = actual_val
                    opex_val = 0.0
                elif category == "Operating Expense":
                    # Add occasional synthetic anomaly spike for R&D/Marketing
                    spike = 1.65 if (acc_id == 3002 and month == 11) or (acc_id == 4002 and month == 7 and year == 2025) else 1.0
                    base_val = np.random.uniform(15000, 110000) * growth_factor * spike
                    actual_val = round(base_val, 2)
                    cogs_val = 0.0
                    opex_val = actual_val
                else: # Depreciation
                    base_val = np.random.uniform(8000, 25000)
                    actual_val = round(base_val, 2)
                    cogs_val = 0.0
                    opex_val = actual_val
                
                trans_id += 1
                records.append({
                    "TransactionID": trans_id,
                    "DateKey": date_key,
                    "AccountID": acc_id,
                    "DepartmentID": dept_id,
                    "CostCenterID": cc_id,
                    "BusinessUnitID": bu_id,
                    "GeoID": geo_id,
                    "ScenarioID": 1, # Actual
                    "Amount": actual_val,
                    "RevenueAmount": actual_val if category == "Revenue" else 0.0,
                    "COGSAmount": cogs_val,
                    "OpExAmount": opex_val,
                    "NetProfitImpact": actual_val if category == "Revenue" else -actual_val,
                    "IsAnomaly": 1 if (acc_id in [3002, 4002] and (month in [7, 11]) and (year == 2025)) else 0
                })

    fact_financials = pd.DataFrame(records)

    # 9. GENERATING FACT_BUDGET
    print("[9/10] Generating Fact_Budget (Target Allocations)...")
    budget_records = []
    budget_id = 500000

    # Budget is set annually with variance targets vs actual baseline
    actual_agg = fact_financials.groupby(["DateKey", "AccountID", "DepartmentID", "CostCenterID", "BusinessUnitID", "GeoID"])["Amount"].sum().reset_index()

    for row in actual_agg.itertuples():
        budget_id += 1
        acc_info = dim_account[dim_account["AccountID"] == row.AccountID].iloc[0]
        is_rev = acc_info["AccountCategory"] == "Revenue"
        
        # Budget target is tighter: +5% on revenue target, -4% on expense target
        target_multiplier = 1.05 if is_rev else 0.96
        budget_amount = round(row.Amount * target_multiplier * np.random.uniform(0.98, 1.03), 2)
        
        budget_records.append({
            "BudgetKey": budget_id,
            "DateKey": row.DateKey,
            "AccountID": row.AccountID,
            "DepartmentID": row.DepartmentID,
            "CostCenterID": row.CostCenterID,
            "BusinessUnitID": row.BusinessUnitID,
            "GeoID": row.GeoID,
            "ScenarioID": 2, # Budget
            "BudgetAmount": budget_amount
        })

    fact_budget = pd.DataFrame(budget_records)

    # 10. GENERATING FACT_FORECAST
    print("[10/10] Generating Fact_Forecast (Rolling Snapshots)...")
    forecast_records = []
    forecast_id = 800000

    for row in actual_agg.itertuples():
        forecast_id += 1
        acc_info = dim_account[dim_account["AccountID"] == row.AccountID].iloc[0]
        is_rev = acc_info["AccountCategory"] == "Revenue"
        
        # Forecast adjusts based on YTD trend
        forecast_multiplier = 1.03 if is_rev else 0.98
        forecast_amount = round(row.Amount * forecast_multiplier * np.random.uniform(0.97, 1.02), 2)
        
        forecast_records.append({
            "ForecastKey": forecast_id,
            "DateKey": row.DateKey,
            "AccountID": row.AccountID,
            "DepartmentID": row.DepartmentID,
            "CostCenterID": row.CostCenterID,
            "BusinessUnitID": row.BusinessUnitID,
            "GeoID": row.GeoID,
            "ScenarioID": 3, # Forecast
            "ForecastAmount": forecast_amount
        })

    fact_forecast = pd.DataFrame(forecast_records)

    # EXPORT ALL CSV FILES
    print("\nExporting Datasets to CSV Data Warehouse storage...")
    dim_date.to_csv(os.path.join(DATA_DIR, "dim_date.csv"), index=False)
    dim_account.to_csv(os.path.join(DATA_DIR, "dim_account.csv"), index=False)
    dim_department.to_csv(os.path.join(DATA_DIR, "dim_department.csv"), index=False)
    dim_businessunit.to_csv(os.path.join(DATA_DIR, "dim_businessunit.csv"), index=False)
    dim_geography.to_csv(os.path.join(DATA_DIR, "dim_geography.csv"), index=False)
    dim_costcenter.to_csv(os.path.join(DATA_DIR, "dim_costcenter.csv"), index=False)
    dim_scenario.to_csv(os.path.join(DATA_DIR, "dim_scenario.csv"), index=False)
    
    fact_financials.to_csv(os.path.join(DATA_DIR, "fact_financials.csv"), index=False)
    fact_budget.to_csv(os.path.join(DATA_DIR, "fact_budget.csv"), index=False)
    fact_forecast.to_csv(os.path.join(DATA_DIR, "fact_forecast.csv"), index=False)

    print("=" * 60)
    print("SUCCESS: FP&A Enterprise Data Warehouse Datasets Generated!")
    print(f"Fact_Financials: {len(fact_financials):,} records")
    print(f"Fact_Budget:     {len(fact_budget):,} records")
    print(f"Fact_Forecast:   {len(fact_forecast):,} records")
    print("=" * 60)

if __name__ == "__main__":
    generate_star_schema()
