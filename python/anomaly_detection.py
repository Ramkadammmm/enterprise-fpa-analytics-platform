"""
Enterprise FP&A Analytics Platform - OpEx Anomaly & Outlier Detection Engine
Author: Enterprise Data & Analytics Engineering
Description: Identifies unusual general ledger transaction spikes and budget breaches 
             using Isolation Forest and Z-Score statistical techniques.
"""

import os
import pandas as pd
import numpy as np
from sklearn.ensemble import IsolationForest

DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "data")

def detect_anomalies():
    print("=" * 60)
    print("RUNNING ENTERPRISE OPEX ANOMALY DETECTION ENGINE")
    print("=" * 60)

    fact_fin = pd.read_csv(os.path.join(DATA_DIR, "fact_financials.csv"))
    dim_acc = pd.read_csv(os.path.join(DATA_DIR, "dim_account.csv"))
    dim_dept = pd.read_csv(os.path.join(DATA_DIR, "dim_department.csv"))

    # Filter to Operating Expenses
    opex_df = fact_fin[fact_fin["OpExAmount"] > 0].copy()

    # 1. Z-Score Statistical Method
    mean_val = opex_df["OpExAmount"].mean()
    std_val = opex_df["OpExAmount"].std()
    opex_df["Z_Score"] = (opex_df["OpExAmount"] - mean_val) / std_val
    opex_df["Is_ZScore_Outlier"] = (opex_df["Z_Score"].abs() > 2.5).astype(int)

    # 2. Machine Learning Method: Isolation Forest
    features = opex_df[["OpExAmount", "DepartmentID", "AccountID"]]
    iso = IsolationForest(contamination=0.03, random_state=42)
    opex_df["IsoForest_Score"] = iso.fit_predict(features)
    opex_df["Is_IsoForest_Anomaly"] = (opex_df["IsoForest_Score"] == -1).astype(int)

    # Enrich with metadata
    enriched = opex_df.merge(dim_acc[["AccountID", "AccountName"]], on="AccountID") \
                      .merge(dim_dept[["DepartmentID", "DepartmentName"]], on="DepartmentID")

    anomalies = enriched[enriched["Is_IsoForest_Anomaly"] == 1]
    
    print(f"Total OpEx Transactions Analyzed: {len(opex_df):,}")
    print(f"Anomalies Detected (Isolation Forest): {len(anomalies):,}")
    print(f"Anomalies Detected (Z-Score > 2.5):   {opex_df['Is_ZScore_Outlier'].sum():,}")

    print("\nTop 5 Flagged Expense Anomaly Spikes:")
    top_flagged = anomalies.sort_values(by="OpExAmount", ascending=False).head(5)
    for _, row in top_flagged.iterrows():
        print(f"  [TxID #{row['TransactionID']}] {row['DepartmentName']} | {row['AccountName']} | Amount: ${row['OpExAmount']:,.2f} | Z-Score: {row['Z_Score']:.2f}")

    anomalies_output_path = os.path.join(DATA_DIR, "opex_anomalies.csv")
    anomalies.to_csv(anomalies_output_path, index=False)
    print(f"\nExported anomaly analysis to {anomalies_output_path}")
    print("=" * 60)

if __name__ == "__main__":
    detect_anomalies()
