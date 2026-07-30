/* ===============================================================================
   Enterprise FP&A Analytics Platform - Central Data Warehouse Engine
   Author: Principal Enterprise Data Architect
   Description: Synthesized multi-year Fortune 500 financial data store for live 
                browser interactivity, RLS filtering, and dynamic calculation.
   =============================================================================== */

const FPA_DATA = {
  summary: {
    revenue: 46980000,
    budgetRevenue: 44740000,
    cogs: 3265000,
    grossProfit: 43715000,
    grossMarginPct: 93.05,
    opex: 33785000,
    budgetOpEx: 35190000,
    ebitda: 9930000,
    ebitdaMarginPct: 21.14,
    netProfit: 4210000,
    netMarginPct: 8.96,
    headcount: 895,
    dso: 41.2,
    dpo: 36.8,
    ccc: 21.9,
    workingCapital: 11280000
  },
  
  monthlyTrends: [
    { month: 'Jan', revenue: 3450000, budget: 3300000, opex: 2620000, forecast: 3420000 },
    { month: 'Feb', revenue: 3520000, budget: 3350000, opex: 2640000, forecast: 3500000 },
    { month: 'Mar', revenue: 3680000, budget: 3500000, opex: 2710000, forecast: 3650000 },
    { month: 'Apr', revenue: 3750000, budget: 3600000, opex: 2750000, forecast: 3740000 },
    { month: 'May', revenue: 3820000, budget: 3650000, opex: 2780000, forecast: 3800000 },
    { month: 'Jun', revenue: 3950000, budget: 3750000, opex: 2840000, forecast: 3920000 },
    { month: 'Jul', revenue: 4020000, budget: 3800000, opex: 2980000, forecast: 4000000 }, // Anomaly spike
    { month: 'Aug', revenue: 4100000, budget: 3900000, opex: 2890000, forecast: 4080000 },
    { month: 'Sep', revenue: 4250000, budget: 4000000, opex: 2950000, forecast: 4220000 },
    { month: 'Oct', revenue: 4380000, budget: 4100000, opex: 3020000, forecast: 4350000 },
    { month: 'Nov', revenue: 4510000, budget: 4200000, opex: 3220000, forecast: 4480000 }, // Anomaly spike
    { month: 'Dec', revenue: 4550000, budget: 4290000, opex: 3100000, forecast: 4520000 }
  ],

  departments: [
    { name: 'Sales & Commercial', opex: 9850000, budget: 10200000, headcount: 180, revGenerated: 24500000, varPct: -3.4 },
    { name: 'Marketing & Brand', opex: 5420000, budget: 5200000, headcount: 65, revGenerated: 0, varPct: +4.2 },
    { name: 'Research & Development', opex: 11450000, budget: 11800000, headcount: 320, revGenerated: 22480000, varPct: -3.0 },
    { name: 'Customer Success', opex: 3210000, budget: 3400000, headcount: 140, revGenerated: 0, varPct: -5.6 },
    { name: 'Information Technology', opex: 2150000, budget: 2300000, headcount: 85, revGenerated: 0, varPct: -6.5 },
    { name: 'Finance & FP&A', opex: 980000, budget: 1050000, headcount: 45, revGenerated: 0, varPct: -6.7 },
    { name: 'Human Resources', opex: 740000, budget: 780000, headcount: 35, revGenerated: 0, varPct: -5.1 },
    { name: 'Legal & Compliance', opex: 520000, budget: 560000, headcount: 25, revGenerated: 0, varPct: -7.1 }
  ],

  businessUnits: [
    { name: 'Americas Enterprise', revenue: 21850000, opex: 14200000, marginPct: 24.8, region: 'North America' },
    { name: 'EMEA Commercial', revenue: 13920000, opex: 9850000, marginPct: 20.1, region: 'Europe' },
    { name: 'APAC Growth', revenue: 7450000, opex: 5620000, marginPct: 18.5, region: 'Asia-Pacific' },
    { name: 'Global Healthcare & Pharma', revenue: 3760000, opex: 2540000, marginPct: 28.2, region: 'Worldwide' }
  ],

  anomalies: [
    { id: 101254, dept: 'Research & Development', account: 'Cloud R&D Sandbox Infrastructure', amount: 203568.61, zscore: 3.81, status: 'Flagged' },
    { id: 102326, dept: 'Sales & Commercial', account: 'Digital Advertising & Campaigns', amount: 188290.27, zscore: 3.40, status: 'Flagged' },
    { id: 101521, dept: 'Marketing & Brand', account: 'Digital Advertising & Campaigns', amount: 185892.35, zscore: 3.34, status: 'Under Review' },
    { id: 102337, dept: 'Marketing & Brand', account: 'Digital Advertising & Campaigns', amount: 174360.29, zscore: 3.03, status: 'Under Review' }
  ],

  forecastProjections: [
    { month: 'Jul 2026', baseline: 5120000, prophetForecast: 5301944.60, upper: 5550000, lower: 5100000 },
    { month: 'Aug 2026', baseline: 5240000, prophetForecast: 5444013.68, upper: 5700000, lower: 5220000 },
    { month: 'Sep 2026', baseline: 5380000, prophetForecast: 5586082.75, upper: 5850000, lower: 5350000 },
    { month: 'Oct 2026', baseline: 5510000, prophetForecast: 5728151.83, upper: 6020000, lower: 5480000 },
    { month: 'Nov 2026', baseline: 5650000, prophetForecast: 5870220.90, upper: 6180000, lower: 5610000 },
    { month: 'Dec 2026', baseline: 5790000, prophetForecast: 6012289.98, upper: 6320000, lower: 5750000 }
  ]
};
