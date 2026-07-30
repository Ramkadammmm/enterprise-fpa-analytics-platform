-- ===============================================================================
-- Enterprise FP&A Data Warehouse - Data Seeding (DML)
-- Architect: Principal Enterprise Data Architect
-- ===============================================================================

USE EDW_FPA_Enterprise;
GO

-- Seed Dim_Scenario
INSERT INTO dbo.Dim_Scenario (ScenarioID, ScenarioName, Description) VALUES
(1, 'Actual', 'Historical general ledger actual financial results'),
(2, 'Budget', 'Board-approved annual operating budget'),
(3, 'Forecast', 'Rolling quarterly 12-month re-forecast'),
(4, 'Prior Year Actual', 'Prior year historical baseline for YoY comparative analysis');

-- Seed Dim_Department
INSERT INTO dbo.Dim_Department (DepartmentID, DepartmentName, DepartmentHead, HeadRole, TargetHeadcount) VALUES
(10, 'Sales & Commercial', 'Sarah Jenkins', 'VP Commercial', 180),
(20, 'Marketing & Brand', 'Michael Chang', 'VP Marketing', 65),
(30, 'Research & Development', 'Dr. Aris Thorne', 'CTO & SVP R&D', 320),
(40, 'Customer Success', 'Elena Rostova', 'VP Customer Operations', 140),
(50, 'Information Technology', 'David Miller', 'CIO', 85),
(60, 'Finance & FP&A', 'Marcus Vance', 'CFO', 45),
(70, 'Human Resources', 'Rachel Adams', 'CHRO', 35),
(80, 'Legal & Compliance', 'Jonathan Sterling', 'General Counsel', 25);

-- Seed Dim_BusinessUnit
INSERT INTO dbo.Dim_BusinessUnit (BusinessUnitID, BusinessUnitName, Division, PrimaryRegion) VALUES
(1, 'Americas Enterprise', 'Enterprise SaaS & Hardware', 'North America'),
(2, 'EMEA Commercial', 'Commercial & Mid-Market', 'Europe & MEA'),
(3, 'APAC Growth', 'Emerging Markets & APAC', 'Asia-Pacific'),
(4, 'Global Healthcare & Pharma', 'Specialized Enterprise Solutions', 'Worldwide');

-- Seed Dim_Geography
INSERT INTO dbo.Dim_Geography (GeoID, Country, Region, CurrencyCode, ExchangeRateToUSD) VALUES
(101, 'United States', 'North America', 'USD', 1.0000),
(102, 'United Kingdom', 'EMEA', 'GBP', 1.2800),
(103, 'Germany', 'EMEA', 'EUR', 1.0900),
(104, 'Switzerland', 'EMEA', 'CHF', 1.1200),
(105, 'Singapore', 'APAC', 'SGD', 0.7400),
(106, 'Japan', 'APAC', 'JPY', 0.0067),
(107, 'Australia', 'APAC', 'AUD', 0.6600);

-- Seed Dim_CostCenter
INSERT INTO dbo.Dim_CostCenter (CostCenterID, CostCenterName, DepartmentID, BusinessUnitID) VALUES
(101, 'CC-Americas Sales', 10, 1),
(102, 'CC-EMEA Sales', 10, 2),
(103, 'CC-APAC Sales', 10, 3),
(201, 'CC-Global Demand Gen', 20, 1),
(301, 'CC-Platform Engineering', 30, 1),
(302, 'CC-AI & ML Labs', 30, 1),
(401, 'CC-Global Support', 40, 1),
(501, 'CC-Enterprise IT', 50, 1),
(601, 'CC-Corporate FP&A', 60, 1),
(701, 'CC-Talent Acquisition', 70, 1),
(801, 'CC-Legal Governance', 80, 1);

-- Note: Fact tables bulk inserted via Enterprise ETL pipeline (python/etl_pipeline.py)
PRINT 'Enterprise FP&A Dimension Tables Seeded Successfully.';
