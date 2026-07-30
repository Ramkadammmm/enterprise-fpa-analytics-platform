/* ===============================================================================
   Enterprise FP&A Analytics Platform - Power Query (M) ETL Scripts
   Author: Senior Power BI & Data Engineer
   Description: Complete M language code for Power Query transformations, query folding, 
                dynamic parameterization, and dimension unpivoting.
   =============================================================================== */

// 1. Parameter: Server & Database Environment
let
    ServerName = "edw-synapse-fpa.database.windows.net",
    DatabaseName = "EDW_FPA_Enterprise",

    // 2. Query: Fact_Financials (Query Folded Source)
    Fact_Financials_Source = Sql.Database(ServerName, DatabaseName, [Query="
        SELECT 
            TransactionID, DateKey, AccountID, DepartmentID, CostCenterID, 
            BusinessUnitID, GeoID, ScenarioID, Amount, RevenueAmount, 
            COGSAmount, OpExAmount, NetProfitImpact, IsAnomaly
        FROM dbo.Fact_Financials
    "]),
    Fact_Financials_Typed = Table.TransformColumnTypes(Fact_Financials_Source, {
        {"TransactionID", Int64.Type}, {"DateKey", Int64.Type}, {"AccountID", Int64.Type}, 
        {"DepartmentID", Int64.Type}, {"CostCenterID", Int64.Type}, {"BusinessUnitID", Int64.Type}, 
        {"GeoID", Int64.Type}, {"ScenarioID", Int64.Type}, {"Amount", Currency.Type}, 
        {"RevenueAmount", Currency.Type}, {"COGSAmount", Currency.Type}, {"OpExAmount", Currency.Type}, 
        {"NetProfitImpact", Currency.Type}, {"IsAnomaly", Int64.Type}
    }),

    // 3. Query: Fact_Budget Matrix Unpivoting Pattern
    Fact_Budget_Raw = Csv.Document(File.Contents("C:\EDW_Data\fact_budget.csv"), [Delimiter=",", Columns=9, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    Fact_Budget_Headers = Table.PromoteHeaders(Fact_Budget_Raw, [PromoteAllScalars=true]),
    Fact_Budget_Typed = Table.TransformColumnTypes(Fact_Budget_Headers, {
        {"BudgetKey", Int64.Type}, {"DateKey", Int64.Type}, {"AccountID", Int64.Type}, 
        {"DepartmentID", Int64.Type}, {"CostCenterID", Int64.Type}, {"BusinessUnitID", Int64.Type}, 
        {"GeoID", Int64.Type}, {"ScenarioID", Int64.Type}, {"BudgetAmount", Currency.Type}
    }),

    // 4. Query: Dim_Date Generation Script (Pure M Calendar)
    Fn_CreateDateTable = (StartDate as date, EndDate as date) =>
    let
        DayCount = Duration.Days(EndDate - StartDate) + 1,
        SourceList = List.Dates(StartDate, DayCount, #duration(1, 0, 0, 0)),
        TableFromList = Table.FromList(SourceList, Splitter.SplitByNothing(), {"FullDate"}, null, ExtraValues.Error),
        AddDateKey = Table.AddColumn(TableFromList, "DateKey", each Date.Year([FullDate])*10000 + Date.Month([FullDate])*100 + Date.Day([FullDate]), Int64.Type),
        AddYear = Table.AddColumn(AddDateKey, "Year", each Date.Year([FullDate]), Int64.Type),
        AddQuarter = Table.AddColumn(AddYear, "Quarter", each "Q" & Text.From(Date.QuarterOfYear([FullDate])), type text),
        AddMonthNum = Table.AddColumn(AddQuarter, "MonthNum", each Date.Month([FullDate]), Int64.Type),
        AddMonthName = Table.AddColumn(AddMonthNum, "MonthName", each Date.MonthName([FullDate]), type text),
        AddYearMonth = Table.AddColumn(AddMonthName, "YearMonth", each Date.ToText([FullDate], "yyyy-MM"), type text),
        AddIsPeriodClose = Table.AddColumn(AddYearMonth, "IsPeriodClose", each if [FullDate] = Date.EndOfMonth([FullDate]) then 1 else 0, Int64.Type)
    in
        AddIsPeriodClose
in
    Fact_Financials_Typed
