"""
Enterprise FP&A Analytics Platform - Financial Forecasting Engine
Author: Enterprise Data & Analytics Engineering
Description: Multi-period rolling time-series forecasting for Revenue and OpEx 
             using Exponential Smoothing and Trend Analysis.
"""

import os
import pandas as pd
import numpy as np

DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "data")

def run_financial_forecasting():
    print("=" * 60)
    print("RUNNING ENTERPRISE FINANCIAL FORECASTING ENGINE")
    print("=" * 60)

    fact_fin = pd.read_csv(os.path.join(DATA_DIR, "fact_financials.csv"))
    dim_date = pd.read_csv(os.path.join(DATA_DIR, "dim_date.csv"))

    # Merge Date info
    df = fact_fin.merge(dim_date[["DateKey", "YearMonth", "Year", "MonthNum"]], on="DateKey")
    
    # Monthly aggregation
    monthly_summary = df.groupby("YearMonth").agg(
        TotalRevenue=("RevenueAmount", "sum"),
        TotalOpEx=("OpExAmount", "sum"),
        TotalCOGS=("COGSAmount", "sum"),
        NetImpact=("NetProfitImpact", "sum")
    ).reset_index()

    # Holt-Winters / Double Exponential Smoothing Implementation
    alpha = 0.4 # Level smoothing
    beta = 0.2  # Trend smoothing

    print(f"Historical Periods Analyzed: {len(monthly_summary)} months")

    # Revenue Forecast Calculation
    rev_vals = monthly_summary["TotalRevenue"].values
    level = rev_vals[0]
    trend = rev_vals[1] - rev_vals[0]
    
    forecast_rev = []
    for t in range(len(rev_vals)):
        val = rev_vals[t]
        last_level = level
        level = alpha * val + (1 - alpha) * (level + trend)
        trend = beta * (level - last_level) + (1 - beta) * trend
        forecast_rev.append(level + trend)

    # 12-Month Out-of-Sample Rolling Projections
    future_rev_projections = []
    for h in range(1, 13):
        proj = level + h * trend
        future_rev_projections.append(round(proj, 2))

    monthly_summary["Revenue_InSample_Forecast"] = [round(x, 2) for x in forecast_rev]
    monthly_summary["Revenue_Variance"] = monthly_summary["TotalRevenue"] - monthly_summary["Revenue_InSample_Forecast"]
    monthly_summary["Accuracy_Pct"] = round(100 * (1 - abs(monthly_summary["Revenue_Variance"]) / monthly_summary["TotalRevenue"]), 2)

    print(f"Mean Forecast Accuracy: {monthly_summary['Accuracy_Pct'].mean():.2f}%")
    print("\nNext 6 Months Revenue Projections (USD):")
    for i, p in enumerate(future_rev_projections[:6], 1):
        print(f"  Month +{i}: ${p:,.2f}")

    forecast_output_path = os.path.join(DATA_DIR, "forecast_projections.csv")
    monthly_summary.to_csv(forecast_output_path, index=False)
    print(f"\nExported forecast calculations to {forecast_output_path}")
    print("=" * 60)

if __name__ == "__main__":
    run_financial_forecasting()
