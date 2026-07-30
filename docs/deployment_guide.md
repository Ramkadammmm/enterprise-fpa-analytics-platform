# Enterprise Power BI Service & Gateway Deployment Guide

## Deployment Lifecycle

This guide covers the deployment workflow for publishing the FP&A Analytics Platform to **Power BI Service** in an enterprise tenant environment (Microsoft 365 / Azure Active Directory).

---

## 1. Workspace Configuration

1. **Workspace Name**: `Production-FPA-Analytics-Suite`
2. **License Mode**: Premium Per User (PPU) or Premium Capacity (P1/F64 SKU).
3. **Workspace Roles**:
   - **Admin**: Lead FP&A Platform Architect
   - **Member**: FP&A Analysts & Data Engineers
   - **Viewer**: C-Suite Executives, VPs, Department Heads

---

## 2. On-Premises Data Gateway & Refresh Schedule

1. Install **Power BI Enterprise Gateway** on standard Azure VM.
2. Register SQL Data Warehouse Connection (`EDW_FPA_Enterprise`).
3. Set **Scheduled Refresh**:
   - **Daily 6:00 AM EST**: Full Incremental Refresh of `Fact_Financials`.
   - **End-of-Month**: Automated trigger via Power Automate pipeline.

---

## 3. Dynamic RLS Role Mapping in Power BI Service

Map Azure Active Directory Security Groups to DAX RLS Roles:

| Power BI Service Role | Security Group / User Mapping |
|---|---|
| `CFO_Role` | `SG-CSuite-Executives` |
| `VP_Americas` | `SG-VP-Americas` |
| `Department_Head` | `SG-Department-Managers` |
